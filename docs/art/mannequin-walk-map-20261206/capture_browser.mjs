// Локальная проверка walk preview через отдельный headless Edge и file:// data URIs.
import fs from 'node:fs/promises';
import path from 'node:path';
import {pathToFileURL} from 'node:url';
import {spawn} from 'node:child_process';

const [rootArg, cacheArg, edge] = process.argv.slice(2);
if (!rootArg || !cacheArg || !edge) throw new Error('Usage: node capture_browser.mjs <root> <cache> <edge>');
const root=path.resolve(rootArg), cache=path.resolve(cacheArg);
const manifestPath=path.join(root,'manifest.json'), dataPath=path.join(root,'walk-data.js');
await fs.access(manifestPath); await fs.access(dataPath);
const manifest=JSON.parse(await fs.readFile(manifestPath,'utf8'));
if (!manifest.walk || !Array.isArray(manifest.walk.indices) || !Array.isArray(manifest.walk.durationsMs) || manifest.walk.indices.length!==manifest.walk.durationsMs.length || !manifest.base || !Array.isArray(manifest.items) || manifest.items.length!==4 || !manifest.warrior)
  throw new Error('walk manifest is incomplete');
if (!Number.isInteger(manifest.walk.cyclesPerPass)||manifest.walk.cyclesPerPass<1||manifest.walk.distanceCells!==4)
  throw new Error('walk route metadata is invalid');
const cycleMs=manifest.walk.durationsMs.reduce((sum,value)=>sum+value,0);
const cycleSeconds=cycleMs/1000, passSeconds=cycleSeconds*manifest.walk.cyclesPerPass;
for(const descriptor of [manifest.base,...manifest.items]){
  if(!Array.isArray(descriptor.frameBounds)||!Array.isArray(descriptor.frameSources)||descriptor.frameBounds.length!==descriptor.frameCount||descriptor.frameSources.length!==descriptor.frameCount)
    throw new Error(`Missing frame bounds or canonical sources: ${descriptor.id}`);
  if(descriptor.anchor?.[0]!==128||descriptor.anchor?.[1]!==198||descriptor.scale!==.4)
    throw new Error(`Unexpected outfit geometry: ${descriptor.id}`);
}
if(manifest.warrior.scale!==.4||JSON.stringify(manifest.warrior.anchor)!==JSON.stringify([128,200]))throw new Error('Warrior geometry mismatch');
if(manifest.walk.indices.some(index=>!Number.isInteger(index)||index<0||index>=manifest.base.frameCount)||manifest.walk.durationsMs.some(value=>!Number.isFinite(value)||value<=0))
  throw new Error('walk indices or durations are invalid');

await fs.mkdir(cache,{recursive:true});
const profile=path.join(cache,`profile-cdp-${Date.now()}`); await fs.mkdir(profile,{recursive:true});
const proc=spawn(edge,['--headless=new','--disable-gpu','--no-first-run','--no-default-browser-check','--disable-extensions','--disable-background-networking','--remote-debugging-port=0',`--user-data-dir=${profile}`,'about:blank'],{windowsHide:true,stdio:'ignore'});
const pause=ms=>new Promise(resolve=>setTimeout(resolve,ms));
let ws;
try{
  let port;
  for(let i=0;i<100;i++){try{port=(await fs.readFile(path.join(profile,'DevToolsActivePort'),'utf8')).trim().split(/\\r?\\n/);break;}catch{await pause(200);}}
  if(!port)throw new Error('Headless browser did not expose its isolated debugging port');
  ws=new WebSocket(`ws://127.0.0.1:${port[0]}${port[1]}`);
  await new Promise((resolve,reject)=>{ws.addEventListener('open',resolve,{once:true});ws.addEventListener('error',reject,{once:true});});
  let requestId=0; const requests=new Map();
  ws.addEventListener('message',event=>{const message=JSON.parse(event.data),pending=requests.get(message.id);if(!pending)return;requests.delete(message.id);clearTimeout(pending.timer);message.error?pending.reject(new Error(JSON.stringify(message.error))):pending.resolve(message.result);});
  function call(method,params={},sessionId){const id=++requestId;return new Promise((resolve,reject)=>{const timer=setTimeout(()=>{requests.delete(id);reject(new Error(`CDP timeout: ${method}`));},15000);requests.set(id,{resolve,reject,timer});ws.send(JSON.stringify({id,method,params,...(sessionId?{sessionId}:{})}));});}
  const {targetId}=await call('Target.createTarget',{url:'about:blank'}),{sessionId}=await call('Target.attachToTarget',{targetId,flatten:true});
  const tab=(method,params={})=>call(method,params,sessionId);
  const evaluate=async expression=>{const result=await tab('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(result.exceptionDetails)throw new Error(JSON.stringify(result.exceptionDetails));return result.result.value;};
  const setViewport=async(width,height=1150)=>tab('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});
  const pngExpression="document.getElementById('map').toDataURL('image/png')";
  const canvasGeometry="(()=>{const c=document.getElementById('map');return {width:c.width,height:c.height,cssWidth:c.getBoundingClientRect().width,cssHeight:c.getBoundingClientRect().height}})()";
  const readPng=async()=>{const data=await evaluate(pngExpression);if(typeof data!=='string'||!data.startsWith('data:image/png;base64,'))throw new Error('Canvas did not return PNG');return Buffer.from(data.slice(data.indexOf(',')+1),'base64');};
  const meters=(a,b,epsilon=1e-7)=>Math.abs(a-b)<=epsilon;
  await setViewport(1440);
  await tab('Page.navigate',{url:pathToFileURL(path.join(root,'index.html')).href});
  await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+20000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(window.previewApi?.ready)resolve(true);else if(Date.now()>end)reject('WALK_DATA preview did not become ready');else setTimeout(poll,50);};poll();})`);
  const desktopViewport=await evaluate('({width:innerWidth,scrollWidth:document.documentElement.scrollWidth,height:innerHeight,scrollHeight:document.documentElement.scrollHeight})');
  if(desktopViewport.scrollWidth>1440||desktopViewport.scrollHeight>1150)throw new Error(`Desktop overflow: ${JSON.stringify(desktopViewport)}`);

  const checks={file_url_ready:true,desktopViewport,expected:{canvas:[1440,1100],cycleSeconds,passSeconds,walkFrames:manifest.walk.indices.length,cyclesPerPass:manifest.walk.cyclesPerPass},mapFrames:{'2:1':0,'4:3':0},inplaceCycleComparisons:0,projectionReturns:[],seams:[],toggleChecks:[],controls:{},mobile:[],playback:{}};
  const cells=[[0,0],[0,2],[0,4],[0,6]],canvas=()=>evaluate(canvasGeometry);
  let lastCanvasGeometry;
  function project(x,y,tileH){return [720+(x-y+1)*88,570+(x+y-5)*tileH/2];}
  function exposureAt(seconds){const total=cycleMs;let local=((seconds*1000)%total+total)%total;for(let i=0;i<manifest.walk.durationsMs.length;i++){const duration=manifest.walk.durationsMs[i];if(local<duration)return i;local-=duration;}return 0;}
  function exposureStart(ordinal){let total=0;for(let i=0;i<ordinal;i++)total+=manifest.walk.durationsMs[i];return total;}
  function atFrameTime(cycle,ordinal){return (cycle*cycleMs+exposureStart(ordinal)+Math.min(1,manifest.walk.durationsMs[ordinal]/2))/1000;}
  function expectedProviderFrame(seconds,mode,finished=false){return finished?0:manifest.walk.indices[exposureAt(seconds)];}
  function descriptorFor(index,gear){return gear?manifest.items[index]:manifest.base;}
  function verifyState(state,{mode,projection,seconds,gear,route=true,finished=false}={}){
    if(state.mode!==mode||state.projection!==projection||state.gear!==gear||state.finished!==finished||!state.paused)throw new Error(`State mismatch ${JSON.stringify({mode,projection,gear,finished,got:[state.mode,state.projection,state.gear,state.finished]})}`);
    if(!meters(state.seconds,seconds,1e-7))throw new Error(`Time mismatch ${state.seconds} != ${seconds}`);
    const tileH=projection==='2:1'?88:132;if(JSON.stringify(state.tile)!==JSON.stringify([176,tileH]))throw new Error(`Projection tile mismatch ${projection}`);
    const canvasState=lastCanvasGeometry;if(!canvasState||canvasState.width!==1440||canvasState.height!==1100)throw new Error(`Canvas backing is not 1440x1100: ${JSON.stringify(canvasState)}`);
    if(state.items.length!==4)throw new Error('Expected four moving mannequins');
    const scale=.4*(176/128),passTime=mode==='map'?Math.min(seconds,passSeconds):((seconds%passSeconds)+passSeconds)%passSeconds;
    const progress=mode==='map'?Math.min(1,Math.max(0,passTime/passSeconds)):0;
    const logicalFrame=expectedProviderFrame(seconds,mode,finished);
    if(!meters(state.cycleSeconds,cycleSeconds)||!meters(state.passSeconds,passSeconds))throw new Error('cycle/pass duration mismatch');
    for(let i=0;i<4;i++){
      const descriptor=descriptorFor(i,gear),item=manifest.items[i],rendered=state.items[i],expectedX=route?4*progress:0,expectedY=cells[i][1];
      const frame=logicalFrame,source=descriptor.frameSources[frame],sourceRect=[source%descriptor.columns*descriptor.frameWidth,Math.floor(source/descriptor.columns)*descriptor.frameHeight,descriptor.frameWidth,descriptor.frameHeight];
      if(rendered.id!==item.id||rendered.appearance_id!==descriptor.id)throw new Error(`Appearance identity mismatch ${item.id}/${descriptor.id}`);
      if(!meters(rendered.cell[0],expectedX)||!meters(rendered.cell[1],expectedY))throw new Error(`Trajectory mismatch ${item.id}: ${rendered.cell}, expected ${[expectedX,expectedY]}`);
      if(rendered.frame_index!==frame||rendered.source_frame_index!==source||JSON.stringify(rendered.source_rect)!==JSON.stringify(sourceRect))throw new Error(`Frame source mismatch ${item.id}/${frame}`);
      if(JSON.stringify(rendered.anchor)!==JSON.stringify(project(expectedX,expectedY,tileH))||JSON.stringify(rendered.source_anchor)!==JSON.stringify(descriptor.anchor)||!meters(rendered.scale,scale)||!meters(rendered.scale,state.warrior.scale))throw new Error(`Anchor/scale mismatch ${item.id}`);
      const bounds=descriptor.frameBounds[frame];
      if(bounds){const [x0,y0,x1,y1]=bounds,[ax,ay]=descriptor.anchor,[px,py]=rendered.anchor,s=rendered.scale;const rect=[px-ax*s+x0*s,py-ay*s+y0*s,px-ax*s+x1*s,py-ay*s+y1*s];if(rect[0]<-.01||rect[1]<-.01||rect[2]>1440.01||rect[3]>1100.01)throw new Error(`Actor bbox clipped ${item.id}/${frame}: ${rect}`);}
    }
    if(JSON.stringify(state.warrior.cell)!==JSON.stringify([2,3])||JSON.stringify(state.warrior.anchor)!==JSON.stringify(project(2,3,tileH))||JSON.stringify(state.warrior.source_anchor)!==JSON.stringify([128,200])||!meters(state.warrior.scale,scale))throw new Error('Central Warrior anchor/cell/scale mismatch');
    const warriorRect=[state.warrior.anchor[0]-128*scale,state.warrior.anchor[1]-200*scale,state.warrior.anchor[0]+128*scale,state.warrior.anchor[1]+56*scale];
    if(warriorRect[0]<0||warriorRect[1]<0||warriorRect[2]>1440||warriorRect[3]>1100)throw new Error(`Warrior source bounds clipped: ${warriorRect}`);
    if(state.cycleFrame!==exposureAt(seconds))throw new Error(`Cycle phase mismatch ${state.cycleFrame}/${exposureAt(seconds)}`);
  }
  async function setState({mode,projection,seconds,gear=true,paused=true}){
    await evaluate(`previewApi.setMode('${mode}');previewApi.setProjection('${projection}');previewApi.setGear(${gear});previewApi.setPaused(true);previewApi.setTime(${seconds})`);
    lastCanvasGeometry=await canvas();const state=await evaluate('previewApi.getState()');verifyState(state,{mode,projection,seconds,gear,route:mode==='map',finished:mode==='map'&&seconds>=passSeconds});return state;
  }
  async function screenshot(expression,pathName){const data=await evaluate(expression);await fs.writeFile(path.join(cache,pathName),Buffer.from(data.slice(data.indexOf(',')+1),'base64'));}
  async function cdpScreenshot(filename){const shot=await tab('Page.captureScreenshot',{format:'png'});await fs.writeFile(path.join(cache,filename),Buffer.from(shot.data,'base64'));}

  await fs.mkdir(path.join(cache,'frames'),{recursive:true});
  const mapFrameCount=Math.round(passSeconds*25);
  const mapSampleTimes=Array.from({length:mapFrameCount},(_,i)=>i===0?0:i/25+1e-6).concat(passSeconds);
  for(const [projection,slug] of [['2:1','2x1'],['4:3','4x3']]){
    for(let index=0;index<mapSampleTimes.length;index++){
      const time=mapSampleTimes[index],finished=index===mapSampleTimes.length-1;
      const state=await setState({mode:'map',projection,seconds:time,gear:true});
      if(finished){
        if(!state.finished||state.items.some(item=>item.cell[0]!==4||item.frame_index!==0))throw new Error(`Map endpoint is not held root at x=4: ${projection}`);
      }else if(state.finished)throw new Error(`Map finished too early at ${time}s`);
      const file=path.join(cache,'frames',`map-${slug}`);await fs.mkdir(file,{recursive:true});
      const bytes=await readPng();await fs.writeFile(path.join(file,`${String(index).padStart(3,'0')}.png`),bytes);
      checks.mapFrames[projection]++;
      if(index===0){await fs.writeFile(path.join(cache,`map-${slug}.png`),bytes);await cdpScreenshot(`preview-map-${slug}.png`);}
      if(index===Math.floor(mapFrameCount/2))await fs.writeFile(path.join(cache,`map-frame080-${slug}.png`),bytes);
      if(finished)await fs.writeFile(path.join(cache,`map-endpoint-${slug}.png`),bytes);
    }
  }
  checks.mediaFrames={sampleCountPerProjection:mapSampleTimes.length,intervalMs:40,endpointHoldMs:800,totalDurationMs:passSeconds*1000+800,files:['frames/map-2x1/000.png..160.png','frames/map-4x3/000.png..160.png']};

  for(const [projection,slug] of [['2:1','2x1'],['4:3','4x3']]){
    for(const gear of [true,false]){
      const snapshots=new Map(),modeSlug=gear?'gear':'bare';
      for(const cycle of [0,1,7])for(let phase=0;phase<manifest.walk.indices.length;phase++){
        const time=atFrameTime(cycle,phase),state=await setState({mode:'inplace',projection,seconds:time,gear});
        if(state.finished||state.items.some(item=>item.cell[0]!==0))throw new Error(`In-place pose moved or finished: ${projection}/${modeSlug}/${cycle}/${phase}`);
        if(state.cycleFrame!==phase||state.items.some(item=>item.frame_index!==manifest.walk.indices[phase]))throw new Error(`In-place cycle phase mismatch ${cycle}/${phase}`);
        const png=await readPng(),key=`${cycle}:${phase}`;
        if(cycle===0)snapshots.set(phase,png);else if(!snapshots.get(phase)?.equals(png))throw new Error(`In-place full-canvas pixels differ across cycles for ${projection}/${modeSlug}/${phase}`);
        checks.inplaceCycleComparisons+=cycle===0?0:1;
        const folder=path.join(cache,'frames',`inplace-${slug}-${modeSlug}`,`c${cycle}`);await fs.mkdir(folder,{recursive:true});
        await fs.writeFile(path.join(folder,`${String(phase).padStart(2,'0')}.png`),png);
      }
    }
  }
  if(checks.inplaceCycleComparisons!==64)throw new Error(`Expected 64 in-place cycle image comparisons, got ${checks.inplaceCycleComparisons}`);

  for(const mode of ['map','inplace'])for(const time of [0,.75,3.2,passSeconds]){
    await setState({mode,projection:'2:1',seconds:time,gear:true});const before=await readPng();
    await evaluate("previewApi.setProjection('4:3');previewApi.setProjection('2:1')");const after=await readPng();
    if(!before.equals(after))throw new Error(`Projection return pixels differ: ${mode}/${time}`);
    checks.projectionReturns.push({mode,seconds:time,identical:true});
  }

  const toggleStart=cycleSeconds+atFrameTime(0,Math.min(3,manifest.walk.indices.length-1));
  const toggleState=await setState({mode:'inplace',projection:'2:1',seconds:toggleStart,gear:true}),gearPixels=await readPng();
  await evaluate('previewApi.setGear(false)');let state=await evaluate('previewApi.getState()');
  if(state.seconds!==toggleStart||state.gear!==false)throw new Error('Disabling gear did not preserve time');
  lastCanvasGeometry=await canvas();verifyState(state,{mode:'inplace',projection:'2:1',seconds:toggleStart,gear:false});
  const barePixels=await readPng();
  await evaluate('previewApi.setGear(true)');state=await evaluate('previewApi.getState()');
  if(state.seconds!==toggleStart||state.gear!==true||!(await readPng()).equals(gearPixels))throw new Error('Restoring gear did not restore exact canvas pixels');
  if(barePixels.equals(gearPixels))throw new Error('Gear toggle had no visible pixel effect');
  checks.toggleChecks.push({type:'gear',seconds:toggleStart,preservesTime:true,restoresPixels:true});
  const modeTime=2.345,modeState=await setState({mode:'map',projection:'4:3',seconds:modeTime,gear:true});
  await evaluate("previewApi.setMode('inplace')");state=await evaluate('previewApi.getState()');
  if(state.seconds!==modeTime)throw new Error('Mode toggle did not preserve seconds');
  await evaluate("previewApi.setMode('map')");state=await evaluate('previewApi.getState()');
  if(state.seconds!==modeTime)throw new Error('Returning to map mode changed seconds');
  checks.toggleChecks.push({type:'mode',seconds:modeTime,preservesTime:true});

  for(const boundary of [1,2]){
    const edge=boundary*cycleSeconds,beforeTime=edge-.001,afterTime=edge+.001;
    const before=await setState({mode:'map',projection:'2:1',seconds:beforeTime,gear:true});
    const after=await setState({mode:'map',projection:'2:1',seconds:afterTime,gear:true});
    const expectedDelta=4*(.002/passSeconds),actualDelta=after.items[0].cell[0]-before.items[0].cell[0];
    if(before.cycleFrame!==manifest.walk.indices.length-1||after.cycleFrame!==0||!meters(actualDelta,expectedDelta,1e-6))throw new Error(`Cycle seam teleported or phase failed at ${edge}s: ${actualDelta}/${expectedDelta}`);
    checks.seams.push({boundary,cycleSeconds:edge,sourceFrames:[before.items[0].frame_index,after.items[0].frame_index],worldDelta:actualDelta,expectedDelta});
  }

  // Покадровые команды должны сохранять номер цикла при выборе ordinal внутри цикла.
  const initialCycle=1,initialOrdinal=Math.min(3,manifest.walk.indices.length-2),startFrameTime=atFrameTime(initialCycle,initialOrdinal);
  await setState({mode:'inplace',projection:'2:1',seconds:startFrameTime,gear:true});
  const selectedOrdinal=Math.min(initialOrdinal+1,manifest.walk.indices.length-1);
  await evaluate(`document.getElementById('frame-slider').value='${selectedOrdinal}';document.getElementById('frame-slider').dispatchEvent(new Event('input',{bubbles:true}))`);
  state=await evaluate('previewApi.getState()');
  if(!state.paused||state.cycleFrame!==selectedOrdinal||Math.floor(state.seconds/cycleSeconds)!==initialCycle||state.items.some(item=>item.frame_index!==manifest.walk.indices[selectedOrdinal]))throw new Error('Frame slider did not preserve cycle number/pause/phase');
  await evaluate("document.getElementById('frame-next').click()");state=await evaluate('previewApi.getState()');
  if(!state.paused||state.cycleFrame!==selectedOrdinal+1||Math.floor(state.seconds/cycleSeconds)!==initialCycle)throw new Error('Frame next failed');
  await evaluate("document.getElementById('frame-prev').click()");state=await evaluate('previewApi.getState()');
  if(!state.paused||state.cycleFrame!==selectedOrdinal||Math.floor(state.seconds/cycleSeconds)!==initialCycle)throw new Error('Frame previous failed');
  checks.controls={slider:true,next:true,previous:true,pauses:true,preservesCycleNumber:true};

  await evaluate("previewApi.setMode('map');previewApi.setGear(true);previewApi.setProjection('2:1');previewApi.setTime(0);previewApi.setPaused(false)");await pause(220);
  state=await evaluate('previewApi.getState()');
  if(state.paused||state.seconds<=0||state.items[0].cell[0]<=0)throw new Error('Playback did not advance route');
  const playbackAdvanced=state.seconds;await evaluate(`previewApi.setPaused(true);previewApi.setTime(${Math.max(0,passSeconds-.12)});previewApi.setPaused(false)`);await pause(300);
  state=await evaluate('previewApi.getState()');
  if(!state.finished||!state.paused||state.seconds!==passSeconds||state.items.some(item=>item.cell[0]!==4||item.frame_index!==0))throw new Error('Map pass did not stop at selected root endpoint');
  await evaluate('previewApi.setPaused(false)');state=await evaluate('previewApi.getState()');
  if(state.finished||state.paused||state.seconds!==0||state.items.some(item=>item.cell[0]!==0))throw new Error('Playback from finished endpoint did not restart from route start');
  await evaluate('previewApi.setPaused(true)');
  checks.playback={advancedSeconds:playbackAdvanced,stoppedAtEndpoint:true,restartedFromStart:true};

  for(const width of [760,1100])for(const projection of ['2:1','4:3'])for(const time of [0,passSeconds]){
    await setViewport(width);await evaluate(`previewApi.setMode('map');previewApi.setProjection('${projection}');previewApi.setTime(${time});previewApi.setPaused(true)`);await pause(70);
    const info=await evaluate(`(()=>{const c=document.getElementById('map'),h=document.querySelector('header'),r=c.getBoundingClientRect(),hr=h.getBoundingClientRect(),s=previewApi.getState(),k=r.width/c.width;const rects=s.items.map(item=>{const b=item.bounds;if(!b)return null;const [x0,y0,x1,y1]=b,[ax,ay]=item.source_anchor,[px,py]=item.anchor,z=item.scale;return [r.left+(px-ax*z+x0*z)*k,r.top+(py-ay*z+y0*z)*k,r.left+(px-ax*z+x1*z)*k,r.top+(py-ay*z+y1*z)*k]});return {width:innerWidth,scrollWidth:document.documentElement.scrollWidth,canvasWidth:c.width,canvasCssWidth:r.width,header:[hr.left,hr.top,hr.right,hr.bottom],actorRects:rects,overlap:rects.some(a=>a&&a[0]<hr.right&&a[2]>hr.left&&a[1]<hr.bottom&&a[3]>hr.top)}})()`);
    if(info.scrollWidth>width)throw new Error(`Horizontal overflow at ${width}: ${JSON.stringify(info)}`);
    if(info.overlap)throw new Error(`Controls overlap actor at ${width}/${projection}/${time}: ${JSON.stringify(info)}`);
    checks.mobile.push({width,projection,time,scrollWidth:info.scrollWidth,controlsOverlap:false});
  }
  await setViewport(1440);
  await fs.writeFile(path.join(cache,'browser-checks.json'),JSON.stringify(checks,null,2));
  console.log(JSON.stringify({ok:true,mapFrames:checks.mapFrames,inplaceComparisons:checks.inplaceCycleComparisons,projectionReturns:checks.projectionReturns.length,seams:checks.seams.length,mobile:checks.mobile.length,playback:checks.playback}));
} finally {if(ws)ws.close();proc.kill();}
