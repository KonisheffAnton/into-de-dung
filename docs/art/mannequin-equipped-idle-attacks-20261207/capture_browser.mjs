// Изолированно проверяет idle/attack галерею через file:// и headless Edge.
import fs from 'node:fs/promises';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import { spawn } from 'node:child_process';

const [rootArg, cacheArg, edge] = process.argv.slice(2);
if (!rootArg || !cacheArg || !edge) throw new Error('Usage: node capture_browser.mjs <root> <cache> <edge>');
const root = path.resolve(rootArg), cache = path.resolve(cacheArg);
await fs.access(path.join(root, 'index.html'));
await fs.access(path.join(root, 'animation-data.js'));

await fs.mkdir(cache, { recursive: true });
const profile = path.join(cache, `profile-cdp-${Date.now()}`); await fs.mkdir(profile, { recursive: true });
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
  let requestId = 0; const requests = new Map();
  ws.addEventListener('message', event => {
    const message = JSON.parse(event.data), pending = requests.get(message.id);
    if (!pending) return;
    requests.delete(message.id); clearTimeout(pending.timer);
    message.error ? pending.reject(new Error(JSON.stringify(message.error))) : pending.resolve(message.result);
  });
  function call(method, params = {}, sessionId) {
    const id = ++requestId;
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => { requests.delete(id); reject(new Error(`CDP timeout: ${method}`)); }, 20000);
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
  const state = () => evaluate('previewApi.getState()');
  const readCanvas = async id => {
    const data = await evaluate(`(()=>{const e=Array.from(document.querySelectorAll('.card')).find(card=>card.dataset.itemId===${JSON.stringify(id)}),c=e?.querySelector('canvas');return c?c.toDataURL('image/png'):null})()`);
    if (typeof data !== 'string' || !data.startsWith('data:image/png;base64,')) throw new Error(`Missing card canvas PNG: ${id}`);
    return Buffer.from(data.slice(data.indexOf(',') + 1), 'base64');
  };
  const closeEnough = (a, b, epsilon = 1e-6) => Math.abs(a - b) <= epsilon;
  const safeName = id => id.replace(/[^A-Za-z0-9._-]/g, '_');
  const idsInState = value => value.items.map(item => item.id);
  const exactCount = (actual, expected, label) => { if (actual !== expected) throw new Error(`${label}: expected ${expected}, got ${actual}`); };
  const captures = path.join(cache, 'cards'); await fs.mkdir(captures, { recursive: true });

  await setViewport(1440);
  await tab('Page.navigate', { url: pathToFileURL(path.join(root, 'index.html')).href });
  await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+30000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(window.previewApi?.ready)resolve(true);else if(Date.now()>end)reject('ANIMATION_DATA preview did not become ready');else setTimeout(poll,50);};poll();})`);

  const source = await evaluate(`(()=>{const d=window.ANIMATION_DATA;return {slots:d.slots,items:d.items.map(item=>({id:item.id,label:item.label,group:item.group,anchor:item.anchor,scale:item.scale,embeddedReference:typeof item.referenceImage==='string'&&item.referenceImage.startsWith('data:image/png;base64,'),clips:Object.fromEntries(['idle','attack'].map(name=>{const c=item.clips[name];return [name,{frameCount:c.frameCount,columns:c.columns,frameWidth:c.frameWidth,frameHeight:c.frameHeight,frameMs:c.frameMs,frameSources:c.frameSources,bounds:c.bounds,embedded:typeof c.image==='string'&&c.image.startsWith('data:image/png;base64,')}]}))}))}})()`);
  exactCount(source.items.length, 12, 'data item count');
  const ids = source.items.map(item => item.id);
  if (new Set(ids).size !== 12 || ids.some(id => typeof id !== 'string' || !id || /[\\/]/.test(id))) throw new Error('Item ids must be unique safe filenames');
  const expectedOrder = ['sword-h1-a1','sword-h1-a2','sword-h2-a1','sword-h2-a2','greatsword-h1-a1','greatsword-h1-a2','greatsword-h2-a1','greatsword-h2-a2','bow-h1-a1','bow-h1-a2','bow-h2-a1','bow-h2-a2'];
  if (JSON.stringify(ids) !== JSON.stringify(expectedOrder)) throw new Error('Item ids are not in the required weapon/outfit order');
  const groupCounts = Object.fromEntries(['single', 'twohand', 'ranged'].map(group => [group, source.items.filter(item => item.group === group).length]));
  if (JSON.stringify(groupCounts) !== JSON.stringify({ single: 4, twohand: 4, ranged: 4 })) throw new Error(`Weapon group counts mismatch: ${JSON.stringify(groupCounts)}`);
  if (source.items.some(item => JSON.stringify(item.anchor) !== JSON.stringify([128, 198]) || item.scale !== .4 || !item.embeddedReference)) throw new Error('Base pose geometry/image mismatch');
  for (const item of source.items) for (const mode of ['idle', 'attack']) {
    const clip = item.clips[mode];
    if (!clip.embedded || clip.frameCount !== 33 || clip.columns !== 8 || clip.frameWidth !== 256 || clip.frameHeight !== 256 || clip.frameMs !== 100)
      throw new Error(`Invalid ${mode} atlas: ${item.id}`);
    if (clip.frameSources.length !== clip.frameCount || clip.frameSources.some(index => !Number.isInteger(index) || index < 0 || index >= clip.frameCount)) throw new Error(`Invalid canonical frameSources: ${item.id}/${mode}`);
    if (clip.bounds.length !== clip.frameCount || clip.bounds.some(bounds => bounds !== null && (!Array.isArray(bounds) || bounds.length !== 4 || !bounds.every(Number.isFinite)))) throw new Error(`Invalid frame bounds: ${item.id}/${mode}`);
  }
  if (source.slots.length !== 4 || source.slots.map(slot => slot.id).join(',') !== 'head,armor,gloves,boots') throw new Error('Equipment slots must be head/armor/gloves/boots');
  const headerText = await evaluate("document.querySelector('header').innerText");
  if (!/Ходьбы и интеграции в игру нет/.test(headerText) || !/полный набор экипировки будет позже/i.test(headerText) || !/перчатки и сапоги не включены/i.test(headerText) || !/старый пробный вариант/i.test(headerText)) throw new Error(`Required limited-trial wording is missing: ${headerText}`);
  const cardLabels = await evaluate("Array.from(document.querySelectorAll('.card h2')).map(e=>e.textContent)");
  const expectedWeaponLabels = { single: 'Меч', twohand: 'Двуручный меч', ranged: 'Лук' };
  if (cardLabels.length !== 12 || cardLabels.some((label, index) => !label.startsWith(expectedWeaponLabels[source.items[index].group]) || !/H[12]/.test(label) || !/A[12]/.test(label))) throw new Error(`Card labels must identify weapon, head and armor: ${JSON.stringify(cardLabels)}`);
  const forbiddenControls = await evaluate("document.querySelectorAll('#walk,#walk-toggle,[aria-label*=ходьб],[data-mode=walk]').length");
  if (forbiddenControls) throw new Error('A walk control is present in the idle/attack preview');

  const checks = {
    fileUrlReady: true,
    itemCount: 12,
    groupCounts,
    slotWording: true,
    modes: {},
    filters: [],
    frameZeroLoopReturns: [],
    projectionReturns: [],
    detailReturns: [],
    referenceReturns: [],
    controls: {},
    speed: [],
    mobile: []
  };
  const frameSamples = clipFrameCount => [...new Set([0, 6, 12, 24, clipFrameCount - 1].filter(frame => frame >= 0 && frame < clipFrameCount))];
  const selectState = async (mode, projection, nextFrame, paused = true) => {
    await evaluate(`previewApi.setMode('${mode}');previewApi.setProjection('${projection}');previewApi.setFilter('all');previewApi.setReference(false);previewApi.setPaused(true);previewApi.setFrame(${nextFrame});previewApi.setPaused(${paused})`);
    return state();
  };
  const modeFrameCounts = Object.fromEntries(['idle', 'attack'].map(mode => [mode, Math.max(...source.items.map(item => item.clips[mode].frameCount))]));
  if (Object.values(modeFrameCounts).some(count => count < 7)) throw new Error(`Need at least seven global frames for requested poses: ${JSON.stringify(modeFrameCounts)}`);
  const screenshots = path.join(cache, 'screenshots'); await fs.mkdir(screenshots, { recursive: true });

  for (const mode of ['idle', 'attack']) {
    const globalCount = modeFrameCounts[mode], samples = frameSamples(globalCount);
    checks.modes[mode] = { globalFrameCount: globalCount, sampledFrames: samples, projections: {} };
    for (const [projection, slug] of [['2:1', '2x1'], ['4:3', '4x3']]) {
      await evaluate(`previewApi.setMode('${mode}');previewApi.setProjection('${projection}');previewApi.setFilter('all');previewApi.setReference(false);previewApi.setPaused(true);previewApi.setFrame(0)`);
      let current = await state();
      if (current.mode !== mode || current.projection !== projection || current.reference || !current.paused || current.frame !== 0 || current.maxFrames !== globalCount) throw new Error(`Bad initial state ${mode}/${projection}: ${JSON.stringify(current)}`);
      const frameZero = {};
      let checkedStates = 0;
      const outputDir = path.join(captures, mode, slug); await fs.mkdir(outputDir, { recursive: true });
      const screenshotFrames = new Set(samples);
      for (let globalFrame = 0; globalFrame < globalCount; globalFrame++) {
        if (globalFrame !== 0) {
          await evaluate(`previewApi.setFrame(${globalFrame})`);
          current = await state();
        }
        if (current.frame !== globalFrame || current.mode !== mode || current.projection !== projection || !current.paused || current.reference || current.items.length !== 12) throw new Error(`Timeline state mismatch ${mode}/${projection}/${globalFrame}`);
        for (const rendered of current.items) {
          const item = source.items.find(entry => entry.id === rendered.id), clip = item.clips[mode];
          const logicalFrame = globalFrame % clip.frameCount, sourceFrame = clip.frameSources[logicalFrame];
          if (rendered.frame !== logicalFrame || rendered.sourceFrame !== sourceFrame) throw new Error(`Canonical frame mismatch ${mode}/${projection}/${item.id}/${globalFrame}: ${rendered.frame}/${rendered.sourceFrame} expected ${logicalFrame}/${sourceFrame}`);
          if (JSON.stringify(rendered.anchor) !== JSON.stringify([192, 300]) || !closeEnough(rendered.scale, 1) || JSON.stringify(rendered.canvas) !== JSON.stringify([384, 464])) throw new Error(`Normal geometry mismatch ${mode}/${projection}/${item.id}/${globalFrame}`);
          const bounds = clip.bounds[logicalFrame];
          if (JSON.stringify(rendered.bounds) !== JSON.stringify(bounds)) throw new Error(`Rendered bounds mismatch ${mode}/${projection}/${item.id}/${globalFrame}`);
          if (bounds) {
            const [x0, y0, x1, y1] = bounds, [ax, ay] = item.anchor, [px, py] = rendered.anchor, s = rendered.scale;
            const rect = [px - ax * s + x0 * s, py - ay * s + y0 * s, px - ax * s + x1 * s, py - ay * s + y1 * s];
            if (rect[0] < 0 || rect[1] < 0 || rect[2] > 384 || rect[3] > 464) throw new Error(`Pose bbox clipped ${mode}/${projection}/${item.id}/${globalFrame}: ${rect}`);
          }
        }
        checkedStates++;
        if (screenshotFrames.has(globalFrame)) {
          for (const id of ids) {
            const png = await readCanvas(id);
            if (globalFrame === 0) frameZero[id] = png;
            await fs.writeFile(path.join(outputDir, `${safeName(id)}-${String(globalFrame).padStart(2, '0')}.png`), png);
          }
        }
        if (globalFrame === (mode === 'idle' ? 0 : Math.min(6, globalCount - 1))) {
          const metrics = await tab('Page.getLayoutMetrics'), content = metrics.cssContentSize;
          const shot = await tab('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true, fromSurface: true, clip: { x: 0, y: 0, width: content.width, height: content.height, scale: 1 } });
          await fs.writeFile(path.join(screenshots, `${mode}-${slug}.png`), Buffer.from(shot.data, 'base64'));
        }
      }
      await evaluate('previewApi.setFrame(0)');
      for (const id of ids) if (!frameZero[id].equals(await readCanvas(id))) throw new Error(`Frame-zero loop return pixels differ: ${mode}/${projection}/${id}`);
      checks.frameZeroLoopReturns.push({ mode, projection, items: 12, framesChecked: checkedStates, exactPixels: 12 });

      const other = projection === '2:1' ? '4:3' : '2:1';
      const beforeProjection = {};
      for (const id of ids) beforeProjection[id] = await readCanvas(id);
      await evaluate(`previewApi.setProjection('${other}');previewApi.setProjection('${projection}')`);
      for (const id of ids) if (!beforeProjection[id].equals(await readCanvas(id))) throw new Error(`Projection roundtrip differs at frame zero: ${mode}/${projection}/${id}`);
      checks.projectionReturns.push({ mode, projection, through: other, exactCanvases: 12 });

      for (const id of ids) {
        await evaluate(`previewApi.openDetail(${JSON.stringify(id)})`);
        const detailState = await state(), detail = detailState.detail;
        if (!detail || detail.id !== id || JSON.stringify(detail.anchor) !== JSON.stringify([384, 600]) || !closeEnough(detail.scale, 2) || JSON.stringify(detail.canvas) !== JSON.stringify([768, 928])) throw new Error(`Detail geometry mismatch ${mode}/${projection}/${id}`);
        if (detailState.frame !== 0 || detailState.items.length !== 12 || detailState.items.some(item => item.scale !== 1 || JSON.stringify(item.anchor) !== JSON.stringify([192, 300]) || JSON.stringify(item.canvas) !== JSON.stringify([384, 464]))) throw new Error(`Modal changed normal item state ${mode}/${projection}/${id}`);
        const item = source.items.find(entry => entry.id === id), bounds = mode === 'idle' ? item.clips.idle.bounds[0] : item.clips.attack.bounds[0];
        if (JSON.stringify(detail.bounds) !== JSON.stringify(bounds)) throw new Error(`Modal bounds mismatch ${mode}/${projection}/${id}`);
        const rect = await evaluate(`(()=>{const c=Array.from(document.querySelectorAll('.card')).find(e=>e.dataset.itemId===${JSON.stringify(id)}).querySelector('canvas').getBoundingClientRect();return {width:c.width,height:c.height}})()`);
        if (Math.abs(rect.width / rect.height - 384 / 464) > .002) throw new Error(`Modal aspect ratio changed ${mode}/${projection}/${id}`);
        await evaluate('previewApi.closeDetail()');
        if ((await state()).detail !== null || !(await readCanvas(id)).equals(frameZero[id])) throw new Error(`Modal close did not restore frame-zero pixels ${mode}/${projection}/${id}`);
        checks.detailReturns.push({ mode, projection, id, exactPixels: true });
      }

      const currentFrame = Math.min(12, globalCount - 1);
      await evaluate(`previewApi.setFrame(${currentFrame})`);
      const currentBuffers = {}; for (const id of ids) currentBuffers[id] = await readCanvas(id);
      const preservedFrame = (await state()).frame;
      await evaluate('previewApi.setReference(true)');
      current = await state();
      if (!current.reference || current.frame !== preservedFrame) throw new Error(`Reference toggle changed timeline ${mode}/${projection}`);
      await evaluate('previewApi.setFrame(0)');
      if ((await state()).frame !== 0) throw new Error('Setting frame while reference is on failed');
      // Исходник здесь без вещей; он намеренно отличается от одетого кадра 0.
      const sourceChecks = await evaluate(`(async()=>{
        const out=[];
        for(const item of window.ANIMATION_DATA.items){
          const image=new Image();image.src=item.referenceImage;await image.decode();
          const source=document.createElement('canvas');source.width=256;source.height=256;
          const ctx=source.getContext('2d');ctx.drawImage(image,0,0);
          const src=ctx.getImageData(0,0,256,256).data;
          const canvas=Array.from(document.querySelectorAll('.card')).find(e=>e.dataset.itemId===item.id).querySelector('canvas');
          const dst=canvas.getContext('2d').getImageData(0,0,384,464).data;
          let opaque=0,mismatches=0;
          for(let y=0;y<256;y++)for(let x=0;x<256;x++){
            const s=(y*256+x)*4;if(src[s+3]!==255)continue;
            const d=((y+102)*384+x+64)*4;opaque++;
            if(src[s]!==dst[d]||src[s+1]!==dst[d+1]||src[s+2]!==dst[d+2]||dst[d+3]!==255)mismatches++;
          }
          out.push({id:item.id,opaque,mismatches});
        }
        return out;
      })()`);
      if (sourceChecks.some(item => item.opaque < 500 || item.mismatches)) throw new Error(`Reference source pixel mismatch ${mode}/${projection}: ${JSON.stringify(sourceChecks)}`);
      await evaluate(`previewApi.setFrame(${currentFrame})`);
      current = await state(); if (current.frame !== currentFrame || !current.reference) throw new Error('Reference mode did not preserve selected global frame');
      await evaluate('previewApi.setReference(false)'); current = await state();
      if (current.reference || current.frame !== currentFrame) throw new Error('Disabling reference mode changed global frame');
      for (const id of ids) if (!currentBuffers[id].equals(await readCanvas(id))) throw new Error(`Returning from reference pose failed at ${mode}/${projection}/${id}`);
      checks.referenceReturns.push({ mode, projection, exactSourceStill: 12, exactCurrentFrame: 12, preservedFrame: currentFrame });

      checks.modes[mode].projections[projection] = { checkedFrames: checkedStates, sampledFrames: samples.length, frameZeroReturn: true };
    }
  }

  // Все фильтры должны показывать правильные наборы; возврат к «Все» восстанавливает полный каталог.
  await evaluate("previewApi.setMode('idle');previewApi.setProjection('2:1');previewApi.setReference(false);previewApi.setPaused(true);previewApi.setFrame(0);previewApi.setFilter('all')");
  const expectedGroups = { single: 4, twohand: 4, ranged: 4 };
  for (const [group, count] of Object.entries(expectedGroups)) {
    const button = await evaluate(`Array.from(document.querySelectorAll('#filters button')).find(e=>e.dataset.filter===${JSON.stringify(group)})?.textContent||null`);
    if (!button) throw new Error(`Missing filter button: ${group}`);
    await evaluate(`document.querySelector('#filters button[data-filter="${group}"]').click()`);
    const current = await state(), visible = await evaluate("Array.from(document.querySelectorAll('.card:not([hidden])')).map(e=>e.dataset.itemId)");
    const expectedIds = source.items.filter(item => item.group === group).map(item => item.id);
    if (current.filter !== group || current.items.length !== count || JSON.stringify(idsInState(current)) !== JSON.stringify(expectedIds) || JSON.stringify(visible) !== JSON.stringify(expectedIds)) throw new Error(`Filter mismatch ${group}`);
    checks.filters.push({ group, count });
  }
  await evaluate("document.querySelector('#filters button[data-filter=all]').click()");
  if ((await state()).items.length !== 12) throw new Error('All filter did not restore twelve cards');
  checks.filters.push({ group: 'all', count: 12 });

  // Проверяет реальные управляющие элементы: mode, slider, шаги, паузу, playback, скорость, reference и Escape.
  await evaluate("previewApi.setMode('idle');previewApi.setPaused(true);previewApi.setFrame(0)");
  await evaluate("document.getElementById('mode-attack').click()");
  let current = await state(); if (current.mode !== 'attack' || current.frame !== 0 || !current.paused) throw new Error('Mode button did not reset to frame zero and preserve pause');
  await evaluate("document.getElementById('mode-idle').click()" );
  current = await state(); if (current.mode !== 'idle' || current.frame !== 0 || !current.paused) throw new Error('Returning to idle did not preserve pause');
  await evaluate("const s=document.getElementById('frame-slider');s.value='4';s.dispatchEvent(new Event('input',{bubbles:true}))");
  current = await state(); if (current.frame !== 4 || !current.paused) throw new Error('Frame slider did not set/pause requested frame');
  await evaluate("document.getElementById('frame-prev').click()"); current = await state(); if (current.frame !== 3 || !current.paused) throw new Error('Previous frame button failed');
  await evaluate("document.getElementById('frame-next').click()"); current = await state(); if (current.frame !== 4 || !current.paused) throw new Error('Next frame button failed');
  await evaluate("document.getElementById('play-toggle').click()"); current = await state(); if (current.paused) throw new Error('Play button did not start');
  await pause(350); current = await state(); if (current.frame === 4) throw new Error('Playback did not advance global frame');
  await evaluate("document.getElementById('play-toggle').click()"); current = await state(); if (!current.paused) throw new Error('Pause button did not stop');
  const pausedFrame = current.frame, pausedImages = {}; for (const id of ids) pausedImages[id] = await readCanvas(id);
  await pause(500); current = await state();
  if (!current.paused || current.frame !== pausedFrame) throw new Error('Paused timeline advanced during 500 ms');
  for (const id of ids) if (!pausedImages[id].equals(await readCanvas(id))) throw new Error(`Paused canvas changed during 500 ms: ${id}`);
  await evaluate('previewApi.openDetail(' + JSON.stringify(ids[0]) + ')');
  await evaluate("document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}))");
  if ((await state()).detail !== null) throw new Error('Escape did not close modal');
  await evaluate("previewApi.setReference(true)"); current = await state();
  if (!current.reference) throw new Error('Reference button/API did not enable static reference');
  await evaluate("document.getElementById('reference-toggle').click()"); current = await state();
  if (current.reference) throw new Error('Reference button did not toggle off');
  checks.controls = { modeButtons: true, slider: true, previous: true, next: true, play: true, pause500msPixelStable: true, escape: true, referenceButton: true };

  const speedResults = [];
  for (const speed of [1, .5]) {
    await evaluate(`previewApi.setMode('idle');previewApi.setFrame(0);previewApi.setSpeed(${speed});previewApi.setPaused(false)`);
    const startFrame = (await state()).frame; await pause(1000); current = await state(); await evaluate('previewApi.setPaused(true)');
    const advanced = (current.frame - startFrame + current.maxFrames) % current.maxFrames;
    if (advanced < (speed === 1 ? 5 : 2) || advanced > (speed === 1 ? 16 : 10)) throw new Error(`Unexpected speed progression for ${speed}×: ${advanced} frames in 1000ms`);
    speedResults.push({ speed, advancedFrames: advanced, elapsedMs: 1000 });
  }
  if (!(speedResults[0].advancedFrames > speedResults[1].advancedFrames)) throw new Error(`1× should advance more frames than 0.5×: ${JSON.stringify(speedResults)}`);
  checks.speed = speedResults;

  // Узкие окна и короткая высота проверяют текст и модальный canvas без деформации.
  for (const width of [900, 760, 440]) for (const mode of ['idle', 'attack']) {
    await setViewport(width, 1000);
    await evaluate(`previewApi.setMode('${mode}');previewApi.setProjection('2:1');previewApi.setReference(false);previewApi.setPaused(true);previewApi.setFrame(0);previewApi.setFilter('all')`);
    const info = await evaluate(`(()=>{const text=[...document.querySelectorAll('h1,.subtitle,.promise,#slots,.card h2,.card .note')].filter(e=>e.getClientRects().length);return {width:innerWidth,scrollWidth:document.documentElement.scrollWidth,textClips:text.filter(e=>e.scrollWidth>e.clientWidth+1||e.scrollHeight>e.clientHeight+1).map(e=>e.textContent),cards:document.querySelectorAll('.card:not([hidden])').length}})()`);
    if (info.scrollWidth > width || info.textClips.length || info.cards !== 12) throw new Error(`Narrow layout issue ${width}/${mode}: ${JSON.stringify(info)}`);
    await setViewport(width, 600); await evaluate(`previewApi.openDetail(${JSON.stringify(ids[0])})`);
    const modal = await evaluate(`(()=>{const e=Array.from(document.querySelectorAll('.card')).find(card=>card.dataset.itemId===${JSON.stringify(ids[0])}),r=e.querySelector('canvas').getBoundingClientRect();return {ratio:r.width/r.height,width:r.width,height:r.height,scrollWidth:document.documentElement.scrollWidth}})()`);
    if (Math.abs(modal.ratio - 384 / 464) > .002 || modal.scrollWidth > width) throw new Error(`Narrow modal aspect/overflow ${width}/${mode}: ${JSON.stringify(modal)}`);
    await evaluate('previewApi.closeDetail()');
    checks.mobile.push({ width, mode, scrollWidth: info.scrollWidth, textClips: 0, modalAspect: modal.ratio, modalCanvas: [modal.width, modal.height] });
  }

  await fs.writeFile(path.join(cache, 'browser-checks.json'), JSON.stringify(checks, null, 2));
  console.log(JSON.stringify({ ok: true, itemCount: 12, groupCounts, modes: Object.fromEntries(Object.entries(checks.modes).map(([mode, info]) => [mode, info.globalFrameCount])), frameZeroReturns: checks.frameZeroLoopReturns.length, projectionReturns: checks.projectionReturns.length, detailReturns: checks.detailReturns.length, referenceReturns: checks.referenceReturns.length, filters: checks.filters.length, mobile: checks.mobile.length, speed: checks.speed }));
} finally {
  if (ws) ws.close();
  proc.kill();
}
