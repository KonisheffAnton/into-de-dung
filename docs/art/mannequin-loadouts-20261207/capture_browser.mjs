// Изолированно проверяет статическую галерею loadouts через file:// и headless Edge.
import fs from 'node:fs/promises';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import { spawn } from 'node:child_process';

const [rootArg, cacheArg, edge] = process.argv.slice(2);
if (!rootArg || !cacheArg || !edge) throw new Error('Usage: node capture_browser.mjs <root> <cache> <edge>');
const root = path.resolve(rootArg), cache = path.resolve(cacheArg);
const dataPath = path.join(root, 'loadout-data.js');
await fs.access(path.join(root, 'index.html'));
await fs.access(dataPath);

await fs.mkdir(cache, { recursive: true });
const profile = path.join(cache, `profile-cdp-${Date.now()}`);
await fs.mkdir(profile, { recursive: true });
const proc = spawn(edge, [
  '--headless=new', '--disable-gpu', '--no-first-run', '--no-default-browser-check',
  '--disable-extensions', '--disable-background-networking', '--remote-debugging-port=0',
  `--user-data-dir=${profile}`, 'about:blank'
], { windowsHide: true, stdio: 'ignore' });
const pause = ms => new Promise(resolve => setTimeout(resolve, ms));
let ws;
try {
  let port;
  for (let i = 0; i < 100; i++) {
    try { port = (await fs.readFile(path.join(profile, 'DevToolsActivePort'), 'utf8')).trim().split(/\r?\n/); break; }
    catch { await pause(200); }
  }
  if (!port) throw new Error('Headless browser did not expose its isolated debugging port');
  ws = new WebSocket(`ws://127.0.0.1:${port[0]}${port[1]}`);
  await new Promise((resolve, reject) => {
    ws.addEventListener('open', resolve, { once: true });
    ws.addEventListener('error', reject, { once: true });
  });
  let requestId = 0;
  const requests = new Map();
  ws.addEventListener('message', event => {
    const message = JSON.parse(event.data), pending = requests.get(message.id);
    if (!pending) return;
    requests.delete(message.id); clearTimeout(pending.timer);
    message.error ? pending.reject(new Error(JSON.stringify(message.error))) : pending.resolve(message.result);
  });
  function call(method, params = {}, sessionId) {
    const id = ++requestId;
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => { requests.delete(id); reject(new Error(`CDP timeout: ${method}`)); }, 15000);
      requests.set(id, { resolve, reject, timer });
      ws.send(JSON.stringify({ id, method, params, ...(sessionId ? { sessionId } : {}) }));
    });
  }
  const { targetId } = await call('Target.createTarget', { url: 'about:blank' });
  const { sessionId } = await call('Target.attachToTarget', { targetId, flatten: true });
  const tab = (method, params = {}) => call(method, params, sessionId);
  const evaluate = async expression => {
    const result = await tab('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true });
    if (result.exceptionDetails) throw new Error(JSON.stringify(result.exceptionDetails));
    return result.result.value;
  };
  const setViewport = (width, height = 1000) => tab('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: false });
  const readCanvas = async id => {
    const expression = `(()=>{const e=Array.from(document.querySelectorAll('.card')).find(card=>card.dataset.itemId===${JSON.stringify(id)});const c=e?.querySelector('canvas');return c?c.toDataURL('image/png'):null})()`;
    const data = await evaluate(expression);
    if (typeof data !== 'string' || !data.startsWith('data:image/png;base64,')) throw new Error(`Missing canvas PNG: ${id}`);
    return Buffer.from(data.slice(data.indexOf(',') + 1), 'base64');
  };
  const state = () => evaluate('previewApi.getState()');
  const visibleIds = () => evaluate("Array.from(document.querySelectorAll('.card:not([hidden])')).map(card=>card.dataset.itemId)");
  const stateIds = current => current.items.map(item => item.id);
  const safeName = id => id.replace(/[^A-Za-z0-9._-]/g, '_');
  const closeEnough = (a, b, epsilon = 1e-6) => Math.abs(a - b) <= epsilon;

  await setViewport(1440);
  await tab('Page.navigate', { url: pathToFileURL(path.join(root, 'index.html')).href });
  await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+20000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(window.previewApi?.ready)resolve(true);else if(Date.now()>end)reject('LOADOUT_DATA preview did not become ready');else setTimeout(poll,50);};poll();})`);

  const source = await evaluate(`(()=>{const d=window.LOADOUT_DATA;return {slots:d.slots,items:d.items.map(({id,label,group,reference,image,imagePath,anchor,scale,bounds,frameWidth,frameHeight})=>({id,label,group,reference,embeddedPng:typeof image==='string'&&image.startsWith('data:image/png;base64,'),imagePath,anchor,scale,bounds,frameWidth,frameHeight})),loaded:Array.from(document.querySelectorAll('.card')).map(card=>({id:card.dataset.itemId,canvas:[card.querySelector('canvas').width,card.querySelector('canvas').height]}))}})()`);
  if (source.items.length !== 16 || source.loaded.length !== 16) throw new Error(`Expected 16 data/cards, got ${source.items.length}/${source.loaded.length}`);
  const ids = source.items.map(item => item.id);
  if (new Set(ids).size !== 16 || ids.some(id => typeof id !== 'string' || !id || /[\\/]/.test(id))) throw new Error('Item ids must be unique safe filenames');
  const counts = Object.fromEntries(['single', 'dual', 'twohand', 'ranged', 'shield'].map(group => [group, source.items.filter(item => item.group === group).length]));
  const expectedCounts = { single: 3, dual: 3, twohand: 3, ranged: 3, shield: 4 };
  if (JSON.stringify(counts) !== JSON.stringify(expectedCounts)) throw new Error(`Weapon group counts mismatch: ${JSON.stringify(counts)}`);
  if (source.items.filter(item => item.reference).length !== 2) throw new Error('Expected exactly two original reference stances');
  if (source.items.some(item => !item.embeddedPng || typeof item.imagePath !== 'string')) throw new Error('Pose images must be embedded PNGs with source paths');
  if (source.items.some(item => item.frameWidth !== 256 || item.frameHeight !== 256 || JSON.stringify(item.anchor) !== JSON.stringify([128, 198]) || item.scale !== .4)) throw new Error('Source pose geometry or common scale mismatch');
  if (source.slots.length !== 4 || source.slots.map(slot => slot.id).join(',') !== 'head,armor,gloves,boots') throw new Error('Slot order/ids mismatch');
  const headerText = await evaluate("document.querySelector('header').innerText");
  if (!/Ходьбу не делаем/.test(headerText) || !/голова/i.test(headerText) || !/брон/i.test(headerText) || !/рукав/i.test(headerText) || !/(штаны|брюки)/i.test(headerText) || !/перчат/i.test(headerText) || !/сапог/i.test(headerText) || !/один предмет/i.test(headerText))
    throw new Error(`Required static stance/slot wording is missing: ${headerText}`);
  const animationControls = await evaluate("document.querySelectorAll('#play-toggle,#restart,#frame-slider,#speed,[aria-label*=скорост],[aria-label*=кадр]').length");
  if (animationControls !== 0) throw new Error(`Animation/movement controls must not be present; found ${animationControls}`);

  const checks = {
    fileUrlReady: true,
    itemCount: source.items.length,
    references: 2,
    groupCounts: counts,
    staticControlsAbsent: animationControls === 0,
    fullArmorSlotWording: true,
    tileProjections: {},
    projectionReturns: [],
    details: [],
    modalAspect: [],
    filters: [],
    staticAfter500ms: [],
    mobile: []
  };
  const captureRoot = path.join(cache, 'cards');
  await fs.mkdir(captureRoot, { recursive: true });
  let baselineByProjection = {};
  for (const [projection, slug] of [['2:1', '2x1'], ['4:3', '4x3']]) {
    await evaluate(`previewApi.setFilter('all');previewApi.closeDetail();previewApi.setProjection('${projection}')`);
    const current = await state();
    if (current.projection !== projection || current.filter !== 'all' || current.items.length !== 16) throw new Error(`Bad initial state for ${projection}`);
    const expectedHeight = projection === '2:1' ? 160 : 240;
    for (const entry of current.items) {
      if (JSON.stringify(entry.anchor) !== JSON.stringify([192, 300]) || !closeEnough(entry.scale, 1) || JSON.stringify(entry.canvas) !== JSON.stringify([384, 464]))
        throw new Error(`Normal-card geometry mismatch: ${projection}/${entry.id}/${JSON.stringify(entry)}`);
      const dataItem = source.items.find(item => item.id === entry.id);
      const [x0, y0, x1, y1] = dataItem.bounds, [ax, ay] = dataItem.anchor, [px, py] = entry.anchor, scale = entry.scale;
      const rect = [px - ax * scale + x0 * scale, py - ay * scale + y0 * scale, px - ax * scale + x1 * scale, py - ay * scale + y1 * scale];
      if (rect[0] < 0 || rect[1] < 0 || rect[2] > 384 || rect[3] > 464) throw new Error(`Normal pose bbox clipped ${entry.id}: ${rect}`);
    }
    if (current.items.some(entry => entry.scale !== current.items[0].scale || JSON.stringify(entry.anchor) !== JSON.stringify(current.items[0].anchor))) throw new Error('Normal cards do not share world scale/anchor');
    const normalCanvasRects = await evaluate("Array.from(document.querySelectorAll('.card canvas')).map(c=>({id:c.closest('.card').dataset.itemId,width:c.getBoundingClientRect().width,height:c.getBoundingClientRect().height}))");
    if (normalCanvasRects.length !== 16 || normalCanvasRects.some(rect => Math.abs(rect.width / rect.height - 384 / 464) > .002)) throw new Error(`Normal canvas aspect ratio mismatch: ${JSON.stringify(normalCanvasRects)}`);
    const itemData = await evaluate("(()=>({tile:window.LOADOUT_DATA.tile,projection:document.body.dataset.projection}))()");
    if (itemData.projection !== projection) throw new Error(`Projection button/API not synchronized: ${projection}`);
    const images = {};
    const folder = path.join(captureRoot, slug); await fs.mkdir(folder, { recursive: true });
    for (const id of ids) {
      const png = await readCanvas(id); images[id] = png;
      await fs.writeFile(path.join(folder, `${safeName(id)}.png`), png);
    }
    baselineByProjection[projection] = images;
    checks.tileProjections[projection] = { tile: [320, expectedHeight], cardCanvas: [384, 464], itemCount: 16, commonScale: 1, bboxesInside: 16 };
    const pageMetrics = await tab('Page.getLayoutMetrics');
    const content = pageMetrics.cssContentSize;
    const screenshot = await tab('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true, fromSurface: true, clip: { x: 0, y: 0, width: content.width, height: content.height, scale: 1 } });
    await fs.writeFile(path.join(cache, `preview-${slug}.png`), Buffer.from(screenshot.data, 'base64'));
  }

  // После полного цикла проекций пиксели каждого из шестнадцати холстов должны вернуться побайтно.
  for (const [start, other] of [['2:1', '4:3'], ['4:3', '2:1']]) {
    await evaluate(`previewApi.setProjection('${start}')`);
    const initial = {};
    for (const id of ids) initial[id] = await readCanvas(id);
    await evaluate(`previewApi.setProjection('${other}');previewApi.setProjection('${start}')`);
    for (const id of ids) if (!initial[id].equals(await readCanvas(id))) throw new Error(`Projection roundtrip pixel mismatch ${start}/${id}`);
    checks.projectionReturns.push({ start, through: other, identicalCanvases: 16 });
  }

  // Каждую группу проверяем по видимости и неизменности геометрии, затем возвращаем общий каталог.
  const normalState = await state();
  const normalSignature = JSON.stringify(normalState.items.map(({ id, anchor, scale, canvas }) => ({ id, anchor, scale, canvas })));
  for (const [group, count] of Object.entries(expectedCounts)) {
    await evaluate(`previewApi.setFilter('${group}')`);
    const filtered = await state(), domIds = await visibleIds();
    const expectedIds = source.items.filter(item => item.group === group).map(item => item.id);
    if (filtered.filter !== group || filtered.items.length !== count || JSON.stringify(stateIds(filtered)) !== JSON.stringify(expectedIds) || JSON.stringify(domIds) !== JSON.stringify(expectedIds))
      throw new Error(`Filter mismatch ${group}: ${JSON.stringify({ state: stateIds(filtered), domIds, expectedIds })}`);
    if (JSON.stringify(filtered.items.map(({ id, anchor, scale, canvas }) => ({ id, anchor, scale, canvas }))) !== JSON.stringify(JSON.parse(normalSignature).filter(item => item.id && expectedIds.includes(item.id))))
      throw new Error(`Filter changed geometry for ${group}`);
    checks.filters.push({ group, count, ids: expectedIds });
  }
  await evaluate("previewApi.setFilter('all')");
  if (JSON.stringify(stateIds(await state())) !== JSON.stringify(ids)) throw new Error('Restoring all filter did not restore original card order');

  // Все 32 enlargement states получают геометрическую проверку; модальные PNG сохраняют полный исходный рисунок.
  const detailRoot = path.join(cache, 'details'); await fs.mkdir(detailRoot, { recursive: true });
  const sampleIds = new Set(source.items.filter((item, index) => index === 0 || item.reference || item.group === 'shield' && index === source.items.findIndex(entry => entry.group === 'shield')).map(item => item.id));
  for (const [projection, slug] of [['2:1', '2x1'], ['4:3', '4x3']]) {
    await evaluate(`previewApi.setProjection('${projection}');previewApi.setFilter('all')`);
    for (const id of ids) {
      await evaluate(`previewApi.openDetail(${JSON.stringify(id)})`);
      const detailState = await state(), detail = detailState.detail;
      if (!detail || detail.id !== id || JSON.stringify(detail.anchor) !== JSON.stringify([384, 600]) || !closeEnough(detail.scale, 2) || JSON.stringify(detail.canvas) !== JSON.stringify([768, 928]))
        throw new Error(`Detail geometry mismatch ${projection}/${id}: ${JSON.stringify(detail)}`);
      const modalRect = await evaluate(`(()=>{const card=Array.from(document.querySelectorAll('.card')).find(e=>e.dataset.itemId===${JSON.stringify(id)}),r=card.querySelector('canvas').getBoundingClientRect();return {width:r.width,height:r.height}})()`);
      if (modalRect.width <= 0 || modalRect.height <= 0 || Math.abs(modalRect.width / modalRect.height - 384 / 464) > .002)
        throw new Error(`Detail canvas aspect ratio changed ${projection}/${id}: ${JSON.stringify(modalRect)}`);
      if (id === ids[0]) checks.modalAspect.push({ width: 1440, height: 1000, ratio: modalRect.width / modalRect.height });
      const dataItem = source.items.find(item => item.id === id), [x0, y0, x1, y1] = dataItem.bounds, [ax, ay] = dataItem.anchor, [px, py] = detail.anchor, scale = detail.scale;
      const rect = [px - ax * scale + x0 * scale, py - ay * scale + y0 * scale, px - ax * scale + x1 * scale, py - ay * scale + y1 * scale];
      if (rect[0] < 0 || rect[1] < 0 || rect[2] > 768 || rect[3] > 928) throw new Error(`Detail pose bbox clipped ${projection}/${id}: ${rect}`);
      if (detailState.items.length !== 16 || detailState.items.some(item => item.scale !== 1 || JSON.stringify(item.anchor) !== JSON.stringify([192, 300]) || JSON.stringify(item.canvas) !== JSON.stringify([384, 464])))
        throw new Error(`Opening detail changed another card's layout ${projection}/${id}`);
      if (sampleIds.has(id)) await fs.writeFile(path.join(detailRoot, `${slug}-${safeName(id)}.png`), await readCanvas(id));
      if (id === ids[0]) {
        await evaluate("document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}))");
        const closed = await state();
        if (closed.detail !== null) throw new Error('Escape did not close the detail card');
      } else {
        await evaluate('previewApi.closeDetail()');
        if ((await state()).detail !== null) throw new Error(`closeDetail failed ${id}`);
      }
      const closedPixels = await readCanvas(id);
      if (!closedPixels.equals(baselineByProjection[projection][id])) throw new Error(`Closing detail did not return exact normal pixels ${projection}/${id}`);
      checks.details.push({ projection, id, scale: 2, canvas: [768, 928], bboxInside: true, closedPixelsRestored: true });
    }
  }

  // Таймер и canvas должны оставаться неизменными: галерея строго статическая.
  for (const [projection, slug] of [['2:1', '2x1'], ['4:3', '4x3']]) {
    await evaluate(`previewApi.setProjection('${projection}');previewApi.setFilter('all');previewApi.closeDetail()`);
    const before = {};
    for (const id of ids) before[id] = await readCanvas(id);
    await pause(500);
    for (const id of ids) if (!before[id].equals(await readCanvas(id))) throw new Error(`Canvas changed without interaction after 500ms: ${projection}/${id}`);
    checks.staticAfter500ms.push({ projection, identicalCanvases: 16 });
  }

  // Узкие окна проверяют реальную ширину страницы и видимость подписей в каждой сетке.
  for (const width of [900, 760, 440]) {
    await setViewport(width, 1000); await pause(80);
    const info = await evaluate(`(()=>{const text=[...document.querySelectorAll('h1,.subtitle,.promise,.slots,.card h2,.card .note')].filter(e=>e.getClientRects().length);return {width:innerWidth,scrollWidth:document.documentElement.scrollWidth,textClips:text.filter(e=>e.scrollWidth>e.clientWidth+1||e.scrollHeight>e.clientHeight+1).map(e=>({text:e.textContent,scroll:[e.scrollWidth,e.scrollHeight],client:[e.clientWidth,e.clientHeight]})),grid:getComputedStyle(document.getElementById('gallery')).gridTemplateColumns,cardCanvases:[...document.querySelectorAll('.card:not([hidden]) canvas')].length}})()`);
    if (info.scrollWidth > width || info.textClips.length || info.cardCanvases !== 16) throw new Error(`Mobile layout issue at ${width}px: ${JSON.stringify(info)}`);
    checks.mobile.push({ width, scrollWidth: info.scrollWidth, textClips: 0, cards: info.cardCanvases, columns: info.grid });
    await setViewport(width, 600);
    await evaluate(`previewApi.openDetail(${JSON.stringify(ids[0])})`);
    const narrowModal = await evaluate(`(()=>{const c=Array.from(document.querySelectorAll('.card')).find(e=>e.dataset.itemId===${JSON.stringify(ids[0])}),r=c.querySelector('canvas').getBoundingClientRect();return {width:r.width,height:r.height,ratio:r.width/r.height,scrollWidth:document.documentElement.scrollWidth}})()`);
    if (Math.abs(narrowModal.ratio - 384 / 464) > .002 || narrowModal.scrollWidth > width) throw new Error(`Narrow modal aspect/overflow issue at ${width}px: ${JSON.stringify(narrowModal)}`);
    checks.modalAspect.push({ width, height: 600, ratio: narrowModal.ratio, renderedCanvas: [narrowModal.width, narrowModal.height] });
    await evaluate('previewApi.closeDetail()');
    await setViewport(width, 1000);
    if (width <= 760) {
      const shot = await tab('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true, fromSurface: true });
      await fs.writeFile(path.join(cache, `mobile-${width}.png`), Buffer.from(shot.data, 'base64'));
    }
  }

  await fs.writeFile(path.join(cache, 'browser-checks.json'), JSON.stringify(checks, null, 2));
  console.log(JSON.stringify({ ok: true, items: checks.itemCount, groups: checks.groupCounts, details: checks.details.length, filters: checks.filters.length, projectionReturns: checks.projectionReturns.length, mobile: checks.mobile.length }));
} finally {
  if (ws) ws.close();
  proc.kill();
}
