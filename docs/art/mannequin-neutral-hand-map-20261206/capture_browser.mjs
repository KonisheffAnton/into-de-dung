// Снимки локальной карты через изолированный headless Edge; кадры сохраняются из настоящего canvas.
import fs from 'node:fs/promises';
import path from 'node:path';
import {pathToFileURL} from 'node:url';
import {spawn} from 'node:child_process';

const [rootArg, cacheArg, edge] = process.argv.slice(2);
if (!rootArg || !cacheArg || !edge) throw new Error('Usage: node capture_browser.mjs <root> <cache> <edge>');
const root = path.resolve(rootArg), cache = path.resolve(cacheArg);
const manifestPath = path.join(root, 'manifest.json');
const mapDataPath = path.join(root, 'map-data.js');
await fs.access(manifestPath);
await fs.access(mapDataPath);
const manifest = JSON.parse(await fs.readFile(manifestPath, 'utf8'));
if (!Array.isArray(manifest.groups) || manifest.groups.length !== 2 || JSON.stringify(manifest.groups.map(group => group.id)) !== JSON.stringify(['neutral', 'guard']))
  throw new Error('Expected neutral and guard groups in manifest');
if (!manifest.warrior || manifest.warrior.scale !== .4 || JSON.stringify(manifest.warrior.anchor) !== JSON.stringify([128,200]))
  throw new Error('Manifest central warrior scale/anchor mismatch');
for (const group of manifest.groups) {
  if (!Array.isArray(group.items) || group.items.length !== 4 || group.items.some(item => item.frameCount !== 33 || item.frameBounds?.length !== 33 || item.frameSources?.length !== 33))
    throw new Error(`Expected four 33-frame items with bounds and canonical sources in ${group.id}`);
  if (group.items.some(item => item.scale !== manifest.warrior.scale || JSON.stringify(item.anchor) !== JSON.stringify([128,198]) || item.durationsMs?.length !== 33))
    throw new Error(`Manifest scale, anchor, or timing mismatch in ${group.id}`);
}

await fs.mkdir(cache, {recursive: true});
const profile = path.join(cache, `profile-cdp-${Date.now()}`);
await fs.mkdir(profile, {recursive: true});
const proc = spawn(edge, ['--headless=new','--disable-gpu','--no-first-run',
  '--no-default-browser-check','--disable-extensions','--disable-background-networking',
  '--remote-debugging-port=0',`--user-data-dir=${profile}`,'about:blank'],
  {windowsHide:true,stdio:'ignore'});
const pause = ms => new Promise(resolve => setTimeout(resolve, ms));
let ws;
try {
  let port;
  for (let i=0;i<100;i++) {
    try { port=(await fs.readFile(path.join(profile,'DevToolsActivePort'),'utf8')).trim().split(/\r?\n/); break; }
    catch { await pause(200); }
  }
  if (!port) throw new Error('Headless browser did not expose its isolated debugging port');
  ws = new WebSocket(`ws://127.0.0.1:${port[0]}${port[1]}`);
  await new Promise((resolve,reject)=>{ws.addEventListener('open',resolve,{once:true});ws.addEventListener('error',reject,{once:true});});
  let next = 0;
  const requests = new Map();
  ws.addEventListener('message',event=>{
    const message=JSON.parse(event.data), pending=requests.get(message.id);
    if (!pending) return;
    requests.delete(message.id); clearTimeout(pending.timer);
    message.error ? pending.reject(new Error(JSON.stringify(message.error))) : pending.resolve(message.result);
  });
  function call(method,params={},sessionId) {
    const id=++next;
    return new Promise((resolve,reject)=>{
      const timer=setTimeout(()=>{requests.delete(id);reject(new Error(`CDP timeout: ${method}`));},15000);
      requests.set(id,{resolve,reject,timer});
      ws.send(JSON.stringify({id,method,params,...(sessionId?{sessionId}:{})}));
    });
  }
  const {targetId}=await call('Target.createTarget',{url:'about:blank'});
  const {sessionId}=await call('Target.attachToTarget',{targetId,flatten:true});
  const tab=(method,params={})=>call(method,params,sessionId);
  const evaluate=async expression=>{
    const result=await tab('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});
    if(result.exceptionDetails)throw new Error(JSON.stringify(result.exceptionDetails));
    return result.result.value;
  };
  const setViewport=async(width,height=1050)=>tab('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});
  const mapCanvas="document.getElementById('map')";
  const canvasPng=`${mapCanvas}.toDataURL('image/png')`;
  const canvasInfo=`(()=>{const c=${mapCanvas};return {width:c.width,height:c.height,cssWidth:c.getBoundingClientRect().width,cssHeight:c.getBoundingClientRect().height}})()`;
  const readPng=async expression=>{
    const data=await evaluate(expression);
    if(typeof data!=='string'||!data.startsWith('data:image/png;base64,'))throw new Error('Map canvas did not return a PNG data URL');
    return Buffer.from(data.slice(data.indexOf(',')+1),'base64');
  };
  await setViewport(1440);
  await tab('Page.navigate',{url:pathToFileURL(path.join(root,'index.html')).href});
  await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+20000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(window.previewApi?.ready)resolve(true);else if(Date.now()>end)reject('MAP_DATA preview did not become ready');else setTimeout(poll,50);};poll();})`);

  const checks={file_url_ready:true,groups:[],frames:[],projection_pixel_return:[],frame_controls:[],mobile:[],stance:[],playback_advanced:false};
  function timeAtFrame(item,index) {
    let elapsed=0;
    for(let frame=0;frame<index;frame++) elapsed+=item.durationsMs[frame];
    return (elapsed+Math.min(1,item.durationsMs[index]/2))/1000;
  }
  function project(cell,tileHeight) {
    return [720+(cell[0]-cell[1])*104,550+(cell[0]+cell[1]-4)*tileHeight/2];
  }
  const expectedCells=[[0,2],[2,0],[2,4],[4,2]], expectedScale=.4*(208/128);
  const geometryExpression=`(()=>{const c=${mapCanvas};return {width:c.width,height:c.height,cssWidth:c.getBoundingClientRect().width,cssHeight:c.getBoundingClientRect().height}})()`;
  function close(a,b,epsilon=1e-7){return Math.abs(a-b)<=epsilon;}
  function verifyState(group,state,logicalFrame,projection,expectedMode='attack') {
    if(state.group!==group.id||state.mode!==expectedMode||!state.paused||state.projection!==projection)throw new Error(`Unexpected preview state ${group.id}/${expectedMode}/${projection}/${logicalFrame}`);
    const tileHeight=projection==='2:1'?104:156;
    if(JSON.stringify(state.tile)!==JSON.stringify([208,tileHeight]))throw new Error(`Wrong tile projection in state: ${group.id}/${projection}`);
    if(state.items.length!==4)throw new Error('Expected four mannequins');
    const actualCanvas=lastCanvasGeometry;
    if(!actualCanvas||actualCanvas.width!==1440||actualCanvas.height!==1000)throw new Error(`Canvas backing must remain 1440x1000, got ${actualCanvas?.width}x${actualCanvas?.height}`);
    if(!close(state.warrior.scale,expectedScale)||JSON.stringify(state.warrior.cell)!==JSON.stringify([2,2])||JSON.stringify(state.warrior.anchor)!==JSON.stringify(project([2,2],tileHeight))||JSON.stringify(state.warrior.source_anchor)!==JSON.stringify([128,200]))throw new Error('Central warrior scale/anchor/cell mismatch');
    for(let index=0;index<4;index++) {
      const item=group.items[index], rendered=state.items[index], cell=expectedCells[index];
      if(rendered.id!==item.id||JSON.stringify(rendered.cell)!==JSON.stringify(cell))throw new Error(`Wrong unit order/cell ${group.id}/${index}`);
      if(rendered.frame_index!==logicalFrame)throw new Error(`Wrong logical frame ${group.id}/${item.id}: ${rendered.frame_index}/${logicalFrame}`);
      const sourceFrame=item.frameSources[logicalFrame], expectedRect=[sourceFrame%item.columns*item.frameWidth,Math.floor(sourceFrame/item.columns)*item.frameHeight,item.frameWidth,item.frameHeight];
      if(rendered.source_frame_index!==sourceFrame||JSON.stringify(rendered.source_rect)!==JSON.stringify(expectedRect))throw new Error(`Canonical source mismatch ${group.id}/${item.id}/${logicalFrame}`);
      if(JSON.stringify(rendered.anchor)!==JSON.stringify(project(cell,tileHeight))||JSON.stringify(rendered.source_anchor)!==JSON.stringify(item.anchor))throw new Error(`Anchor mismatch ${group.id}/${item.id}`);
      if(!close(rendered.scale,expectedScale)||!close(rendered.scale,state.warrior.scale))throw new Error(`World scale mismatch ${group.id}/${item.id}`);
      if(!close(item.scale*(208/128),expectedScale))throw new Error(`Manifest item scale mismatch ${group.id}/${item.id}`);
      const bounds=item.frameBounds[logicalFrame];
      if(bounds!==null) {
        const [x0,y0,x1,y1]=bounds, [sourceAnchorX,sourceAnchorY]=item.anchor, [anchorX,anchorY]=rendered.anchor, scale=rendered.scale;
        const screenBounds=[anchorX-sourceAnchorX*scale+x0*scale,anchorY-sourceAnchorY*scale+y0*scale,anchorX-sourceAnchorX*scale+x1*scale,anchorY-sourceAnchorY*scale+y1*scale];
        if(screenBounds[0]<-.01||screenBounds[1]<-.01||screenBounds[2]>1440.01||screenBounds[3]>1000.01)throw new Error(`Mannequin bbox clipped ${group.id}/${item.id}/${logicalFrame}: ${screenBounds}`);
      }
    }
    const warriorBounds=[state.warrior.anchor[0]-state.warrior.source_anchor[0]*state.warrior.scale,state.warrior.anchor[1]-state.warrior.source_anchor[1]*state.warrior.scale,state.warrior.anchor[0]+(256-state.warrior.source_anchor[0])*state.warrior.scale,state.warrior.anchor[1]+(256-state.warrior.source_anchor[1])*state.warrior.scale];
    if(warriorBounds[0]<0||warriorBounds[1]<0||warriorBounds[2]>1440||warriorBounds[3]>1000)throw new Error(`Central warrior source canvas clipped: ${warriorBounds}`);
  }

  let lastCanvasGeometry=null;
  const originalViewport=await evaluate('({width:innerWidth,scrollWidth:document.documentElement.scrollWidth,height:innerHeight,scrollHeight:document.documentElement.scrollHeight})');
  if(originalViewport.width!==1440||originalViewport.scrollWidth>1440||originalViewport.scrollHeight>1050)throw new Error(`Desktop viewport overflow: ${JSON.stringify(originalViewport)}`);
  checks.viewport1440=originalViewport;

  async function pauseAndCheckGroup(group) {
    await evaluate(`previewApi.setMode('attack');previewApi.setTime(1.234);previewApi.setGroup('${group.id}')`);
    const reset=await evaluate('previewApi.getState()');
    if(reset.group!==group.id||reset.seconds!==0||!reset.paused)throw new Error(`Group switch did not reset to paused frame zero: ${group.id}`);
    await evaluate("previewApi.setMode('stance')");
    const stance=await evaluate('previewApi.getState()');
    if(stance.mode!=='stance'||!stance.paused||stance.seconds!==0||stance.items.some(item=>item.frame_index!==0))throw new Error(`Stance did not show paused frame zero: ${group.id}`);
    checks.stance.push({group:group.id,mode:stance.mode,paused:stance.paused,logicalFrame:stance.items.map(item=>item.frame_index)});
  }
  async function checkFrameControls(group) {
    await evaluate("previewApi.setMode('stance')");
    await evaluate("document.getElementById('frame-next').click()");
    let state=await evaluate('previewApi.getState()');
    if(state.mode!=='attack'||!state.paused||state.items.some(item=>item.frame_index!==1))throw new Error(`Next frame did not select paused attack frame 1: ${group.id}`);
    await evaluate("document.getElementById('frame-slider').value='19';document.getElementById('frame-slider').dispatchEvent(new Event('input',{bubbles:true}))");
    state=await evaluate('previewApi.getState()');
    if(state.mode!=='attack'||!state.paused||state.items.some(item=>item.frame_index!==19))throw new Error(`Frame slider failed: ${group.id}`);
    await evaluate("document.getElementById('frame-prev').click()");
    state=await evaluate('previewApi.getState()');
    if(!state.paused||state.items.some(item=>item.frame_index!==18))throw new Error(`Previous frame did not select frame 18: ${group.id}`);
    checks.frame_controls.push({group:group.id,next:true,slider:true,previous:true,paused:true,stance_selects_attack:true});
  }
  async function checkProjectionReturn(group,time) {
    await evaluate(`previewApi.setMode('attack');previewApi.setPaused(true);previewApi.setTime(${time});previewApi.setProjection('2:1')`);
    const before=await readPng(canvasPng);
    await evaluate("previewApi.setProjection('4:3');previewApi.setProjection('2:1')");
    const after=await readPng(canvasPng);
    if(!before.equals(after))throw new Error(`Projection round trip changed canvas pixels: ${group.id}/${time}`);
    checks.projection_pixel_return.push({group:group.id,seconds:time,identical:true});
  }

  for(const group of manifest.groups) {
    await evaluate(`previewApi.setTime(1.234);previewApi.setGroup('${group.id}')`);
    let state=await evaluate('previewApi.getState()');
    if(state.group!==group.id||state.seconds!==0||!state.paused)throw new Error(`Group reset failed: ${group.id}`);
    checks.groups.push(group.id);
    await pauseAndCheckGroup(group);
    await checkFrameControls(group);
    for(const time of [0,.9,1.8,2.7])await checkProjectionReturn(group,time);

    for(const [projection,slug] of [['2:1','2x1'],['4:3','4x3']]) {
      await evaluate(`previewApi.setMode('stance');previewApi.setPaused(true);previewApi.setProjection('${projection}')`);
      lastCanvasGeometry=await evaluate(geometryExpression);
      const stance=await evaluate('previewApi.getState()');
      verifyState(group,stance,0,projection,'stance');
      await fs.writeFile(path.join(cache,`map-${group.id}-${slug}.png`),await readPng(canvasPng));
      await evaluate("previewApi.setMode('attack');previewApi.setPaused(true)");
      for(let index=0;index<33;index++) {
        await evaluate(`previewApi.setTime(${timeAtFrame(group.items[0],index)})`);
        state=await evaluate('previewApi.getState()');
        lastCanvasGeometry=await evaluate(geometryExpression);
        verifyState(group,state,index,projection);
        const data=await readPng(canvasPng);
        const output=path.join(cache,'frames',`${group.id}-${slug}`); await fs.mkdir(output,{recursive:true});
        await fs.writeFile(path.join(output,`${String(index).padStart(3,'0')}.png`),data);
        if(index===0) {
          const screenshot=await tab('Page.captureScreenshot',{format:'png'});
          await fs.writeFile(path.join(cache,`preview-${group.id}-${slug}.png`),Buffer.from(screenshot.data,'base64'));
        }
        checks.frames.push({group:group.id,projection,index,sourceFrames:state.items.map(item=>item.source_frame_index),scale:state.items[0].scale});
      }
    }
  }
  if(checks.frames.length!==132)throw new Error(`Expected 132 map frame captures, got ${checks.frames.length}`);
  if(JSON.stringify(checks.groups)!==JSON.stringify(['neutral','guard']))throw new Error(`Unexpected map groups: ${checks.groups}`);

  await evaluate("previewApi.setGroup('neutral');previewApi.setMode('attack');previewApi.setPaused(false)");
  await pause(260);
  let playback=await evaluate('previewApi.getState()');
  checks.playback_advanced=playback.mode==='attack'&&!playback.paused&&playback.seconds>0;
  if(!checks.playback_advanced)throw new Error('Attack playback did not advance');
  await evaluate('previewApi.setPaused(true)');

  for(const width of [760,1100]) {
    await setViewport(width);
    await pause(100);
    const mobile=await evaluate(`(()=>{const c=document.getElementById('map'),h=document.querySelector('header'),r=c.getBoundingClientRect(),hr=h.getBoundingClientRect(),s=previewApi.getState();const k=r.width/c.width;let top=Infinity;for(let i=0;i<s.items.length;i++){const item=s.items[i],src=MAP_DATA.groups.find(g=>g.id===s.group).items[i],b=src.frameBounds[item.frame_index];if(b){const y=item.anchor[1]-item.source_anchor[1]*item.scale+b[1]*item.scale;top=Math.min(top,r.top+y*k);}}return {width:innerWidth,scrollWidth:document.documentElement.scrollWidth,canvasWidth:c.width,canvasCssWidth:r.width,headerBottom:hr.bottom,topActorBound:top,overlap:hr.bottom>top}})()`);
    if(mobile.scrollWidth>width)throw new Error(`Horizontal overflow at ${width}px`);
    if(mobile.overlap)throw new Error(`Header overlaps actor bounds at ${width}px: ${JSON.stringify(mobile)}`);
    checks.mobile.push(mobile);
  }

  await setViewport(1440);
  checks.viewport_return=await evaluate('({width:innerWidth,scrollWidth:document.documentElement.scrollWidth,height:innerHeight,scrollHeight:document.documentElement.scrollHeight})');
  if(checks.viewport_return.scrollWidth>1440||checks.viewport_return.scrollHeight>1050)throw new Error(`Desktop return viewport overflow: ${JSON.stringify(checks.viewport_return)}`);
  await fs.writeFile(path.join(cache,'browser-checks.json'),JSON.stringify(checks,null,2));
  console.log(JSON.stringify({ok:true,snapshots:checks.frames.length,groups:checks.groups,projectionPixelReturns:checks.projection_pixel_return.length,frameControls:checks.frame_controls.length,playbackAdvanced:checks.playback_advanced,mobileWidths:checks.mobile.map(item=>item.width)}));
} finally {
  if(ws)ws.close();
  proc.kill();
}
