// Capture only our local preview in a separate headless browser profile.
import fs from 'node:fs/promises';
import path from 'node:path';
import {pathToFileURL} from 'node:url';
import {spawn} from 'node:child_process';
import {createServer} from 'node:http';

const [root, cache, edge] = process.argv.slice(2);
const server=createServer(async(req,res)=>{try {const name=decodeURIComponent(new URL(req.url,'http://127.0.0.1').pathname);const file=path.resolve(root,'.'+name);if(!file.startsWith(path.resolve(root)+path.sep))throw new Error('Outside root');const bytes=await fs.readFile(file);res.setHeader('Content-Type',file.endsWith('.html')?'text/html; charset=utf-8':file.endsWith('.js')?'text/javascript; charset=utf-8':file.endsWith('.png')?'image/png':'application/octet-stream');res.end(bytes);}catch{res.statusCode=404;res.end();}});
await new Promise(r=>server.listen(0,'127.0.0.1',r));
const profile = path.join(cache, `profile-cdp-${Date.now()}`);
await fs.mkdir(profile, {recursive:true});
const proc = spawn(edge, ['--headless=new','--disable-gpu','--no-first-run',
  '--no-default-browser-check','--disable-extensions','--disable-background-networking',
  '--remote-debugging-port=0',`--user-data-dir=${profile}`,'about:blank'],
  {windowsHide:true,stdio:'ignore'});
const pause = ms => new Promise(resolve=>setTimeout(resolve,ms));
let port;
for(let i=0;i<100;i++) {
  try { port=(await fs.readFile(path.join(profile,'DevToolsActivePort'),'utf8')).trim().split(/\r?\n/); break; }
  catch { await pause(200); }
}
if(!port) throw new Error('Headless browser did not expose its isolated debugging port');
const ws = new WebSocket(`ws://127.0.0.1:${port[0]}${port[1]}`);
await new Promise((resolve,reject)=>{ws.addEventListener('open',resolve,{once:true});ws.addEventListener('error',reject,{once:true});});
let next=0; const requests=new Map();
ws.addEventListener('message',e=>{
  const m=JSON.parse(e.data); const pending=requests.get(m.id); if(!pending)return;
  requests.delete(m.id);clearTimeout(pending.timer);
  m.error ? pending.reject(new Error(JSON.stringify(m.error))) : pending.resolve(m.result);
});
function call(method,params={},sessionId) {
  const id=++next;
  return new Promise((resolve,reject)=>{
    const timer=setTimeout(()=>{requests.delete(id);reject(new Error(`CDP timeout: ${method}`));},15000);
    requests.set(id,{resolve,reject,timer});ws.send(JSON.stringify({id,method,params,...(sessionId?{sessionId}:{})}));
  });
}
try {
 const {targetId}=await call('Target.createTarget',{url:'about:blank'});
 const {sessionId}=await call('Target.attachToTarget',{targetId,flatten:true});
 const tab=(method,params={})=>call(method,params,sessionId);
 const evaluate=async expression=>{const r=await tab('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(r.exceptionDetails)throw new Error(JSON.stringify(r.exceptionDetails));return r.result.value;};
 await tab('Emulation.setDeviceMetricsOverride',{width:1440,height:1050,deviceScaleFactor:1,mobile:false});
 await tab('Page.navigate',{url:pathToFileURL(path.join(root,'index.html')).href});
 await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+15000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(window.previewApi?.ready)resolve(true);else if(Date.now()>end)reject('Not ready');else setTimeout(poll,50);};poll();})`);
 await evaluate('previewApi.setPaused(true);previewApi.setTime(0)');
 const manifest=JSON.parse(await fs.readFile(path.join(root,'manifest.json'),'utf8'));
 const checks={file_url_ready:true,projection_return:true,frames:[],groups:[],viewport:await evaluate('({width:innerWidth,scrollWidth:document.documentElement.scrollWidth,height:innerHeight,scrollHeight:document.documentElement.scrollHeight})')};
 if(checks.viewport.scrollWidth>1440)throw new Error('Horizontal overflow');
 const canvases=`[...document.querySelectorAll('canvas')].filter(c=>getComputedStyle(c).display!=='none'&&c.getClientRects().length>0&&c.getBoundingClientRect().width>0).map(c=>c.toDataURL('image/png'))`;
 const canvasGeometry=`[...document.querySelectorAll('canvas')].filter(c=>getComputedStyle(c).display!=='none'&&c.getClientRects().length>0).map(c=>({width:c.width,height:c.height,cssWidth:c.getBoundingClientRect().width,cssHeight:c.getBoundingClientRect().height}))`;
 checks.geometry={normal_bounds_checked:0,enlarged_bounds_checked:0,enlargement_trials:[]};
 function verifyBounds(group,state,geometry,context){
  if(geometry.length!==group.items.length||state.items.length!==group.items.length)throw new Error(`Canvas count mismatch: ${context}`);
  for(let index=0;index<group.items.length;index++){
   const source=group.items[index],rendered=state.items[index],canvas=geometry[index];
   if(rendered.id!==source.id)throw new Error(`Canvas order mismatch: ${context} item ${index}`);
   const bounds=source.frameBounds?.[rendered.frame_index];
   if(!Array.isArray(bounds)||bounds.length!==4)throw new Error(`Missing opaque frameBounds: ${context} item ${source.id} frame ${rendered.frame_index}`);
   const [sx0,sy0,sx1,sy1]=bounds, [ax,ay]=source.anchor, [px,py]=rendered.anchor, scale=rendered.scale;
   if(sx0<0||sy0<0||sx1>source.frameWidth||sy1>source.frameHeight||sx1<sx0||sy1<sy0)throw new Error(`Invalid source bbox: ${context} item ${source.id}`);
   const x0=px-ax*scale+sx0*scale, y0=py-ay*scale+sy0*scale;
   const x1=px-ax*scale+sx1*scale, y1=py-ay*scale+sy1*scale;
   if(x0<-.01||y0<-.01||x1>canvas.width+.01||y1>canvas.height+.01)
    throw new Error(`Rendered alpha bbox clipped: ${context} item ${source.id} frame ${rendered.frame_index} bbox ${[x0,y0,x1,y1]} canvas ${canvas.width}x${canvas.height}`);
  }
 }
 async function waitForLayout(){await pause(60);}
 async function checkEnlargement(group,projection,timeSeconds,cardIndex){
  await evaluate(`previewApi.setProjection('${projection}');previewApi.setTime(${timeSeconds})`);
  const normal=await evaluate('previewApi.getState()'),normalGeometry=await evaluate(canvasGeometry);
  verifyBounds(group,normal,normalGeometry,`normal ${group.id}/${projection}/${timeSeconds}`);
  const normalScale=normal.items[0].scale;
  if(normal.items.some(entry=>Math.abs(entry.scale-normalScale)>1e-8))throw new Error('Normal cards do not share one scale before enlargement');
  await evaluate(`document.querySelectorAll('.card')[${cardIndex}].querySelector('.enlarge').click()`); await waitForLayout();
  const enlarged=await evaluate('previewApi.getState()'),enlargedGeometry=await evaluate(canvasGeometry);
  if(!(enlarged.items[cardIndex].scale>normalScale+1e-8))throw new Error(`Expanded zoom did not grow: ${group.id}/${projection}/${timeSeconds}`);
  verifyBounds(group,enlarged,enlargedGeometry,`enlarged ${group.id}/${projection}/${timeSeconds}`);
  await evaluate(`document.querySelectorAll('.card')[${cardIndex}].querySelector('.enlarge').click()`); await waitForLayout();
  const closed=await evaluate('previewApi.getState()'),closedGeometry=await evaluate(canvasGeometry);
  verifyBounds(group,closed,closedGeometry,`closed ${group.id}/${projection}/${timeSeconds}`);
  if(closed.items.some(entry=>Math.abs(entry.scale-normalScale)>1e-8))throw new Error(`Closing enlargement did not restore normal scale: ${group.id}/${projection}`);
  checks.geometry.enlarged_bounds_checked+=group.items.length;
  checks.geometry.enlargement_trials.push({group:group.id,projection,timeSeconds,cardIndex,normalScale,enlargedScale:enlarged.items[cardIndex].scale,closedScale:closed.items[cardIndex].scale});
 }
 for(const group of manifest.groups){
  if(manifest.groups.length!==2||group.items.length!==5)throw new Error(`Expected two groups with five items: ${group.id}`);
  const expectedFrameCount=group.items[0].frameCount;
  if(group.items.some(item=>item.frameCount!==expectedFrameCount||!Array.isArray(item.frameBounds)||item.frameBounds.length!==expectedFrameCount))throw new Error(`Manifest frameBounds mismatch: ${group.id}`);
  await evaluate(`previewApi.setTime(1.234);previewApi.setGroup('${group.id}');previewApi.setPaused(true)`);await pause(70);
  const groupState=await evaluate('previewApi.getState()');
  if(groupState.group!==group.id)throw new Error('Group selection failed');
  if(groupState.seconds!==0)throw new Error(`Group switch did not reset seconds: ${group.id}`);
  await evaluate(`document.getElementById('frame-next').click();document.getElementById('frame-next').click();document.getElementById('frame-next').click()`);
  let stepped=await evaluate('previewApi.getState()');
  if(!stepped.paused||stepped.items.some(x=>x.frame_index!==3))throw new Error('Next-frame buttons failed');
  await evaluate(`document.getElementById('frame-slider').value=19;document.getElementById('frame-slider').dispatchEvent(new Event('input',{bubbles:true}))`);
  stepped=await evaluate('previewApi.getState()');
  if(!stepped.paused||stepped.items.some(x=>x.frame_index!==19))throw new Error('Frame slider failed');
  await evaluate(`document.getElementById('frame-prev').click()`);
  stepped=await evaluate('previewApi.getState()');
  if(stepped.items.some(x=>x.frame_index!==18))throw new Error('Previous-frame button failed');
  checks.frame_controls??=[];checks.frame_controls.push({group:group.id,next:true,slider:true,previous:true,pauses:true});
  await evaluate(`previewApi.setGroup('${group.id}')`);
  if((await evaluate(`document.getElementById('frame-slider').value`))!=='0')throw new Error('Frame UI did not reset');
  checks.groups.push(group.id);
  for(const t of [0,.9,1.8,2.7]){
   await evaluate(`previewApi.setTime(${t});previewApi.setProjection('2:1')`);
   const before=await evaluate(canvases);await evaluate(`previewApi.setProjection('4:3');previewApi.setProjection('2:1')`);
   if(JSON.stringify(before)!==JSON.stringify(await evaluate(canvases)))throw new Error('Projection return pixels differ');
  }
  for(const [projection,slug] of [['2:1','2x1'],['4:3','4x3']]){
   await evaluate(`previewApi.setProjection('${projection}')`);
   const dir=path.join(cache,'frames',`${group.id}-${slug}`);await fs.mkdir(dir,{recursive:true});let time=0;
   const base=group.items[0];
   for(let i=0;i<base.frameCount;i++){
    await evaluate(`previewApi.setTime(${(time+1)/1000})`);
    const state=await evaluate('previewApi.getState()');
    if(state.items.some(x=>x.frame_index!==i))throw new Error('Wrong animation frame');
    for(let card=0;card<group.items.length;card++){
     const item=group.items[card],expected=item.frameSources?.[i]??i,actual=state.items[card];
     const rect=[expected%item.columns*item.frameWidth,Math.floor(expected/item.columns)*item.frameHeight,item.frameWidth,item.frameHeight];
     if(actual.source_frame_index!==expected||JSON.stringify(actual.source_rect)!==JSON.stringify(rect))throw new Error(`Wrong canonical atlas source: ${group.id}/${i}/${card}`);
    }
    if(new Set(state.items.map(x=>x.scale)).size!==1)throw new Error('Unequal normal card scales');
    verifyBounds(group,state,await evaluate(canvasGeometry),`normal ${group.id}/${projection}/${i}`);
    checks.geometry.normal_bounds_checked+=state.items.length;
    checks.frames.push({group:group.id,projection,index:i,state});
    const pngs=await evaluate(canvases);if(pngs.length!==5)throw new Error('Expected five canvases');
    for(let c=0;c<pngs.length;c++)await fs.writeFile(path.join(dir,`${c}-${String(i).padStart(3,'0')}.png`),Buffer.from(pngs[c].split(',')[1],'base64'));
    if(i===0){const shot=await tab('Page.captureScreenshot',{format:'png'});await fs.writeFile(path.join(cache,`preview-${group.id}-${slug}.png`),Buffer.from(shot.data,'base64'));}
    time+=base.durationsMs[i];
   }
   for(const timeSeconds of [.35,1.25,2.45])await checkEnlargement(group,projection,timeSeconds,2);
  }
 }
 if(JSON.stringify(checks.groups)!==JSON.stringify(['sword','greatsword']))throw new Error(`Unexpected attack groups: ${checks.groups}`);
 const expectedSnapshots=manifest.groups.reduce((sum,group)=>sum+group.items[0].frameCount*2,0);
 if(checks.frames.length!==expectedSnapshots)throw new Error(`Frame capture count mismatch: ${checks.frames.length}/${expectedSnapshots}`);
 await evaluate(`previewApi.setGroup('sword');previewApi.setTime(0);previewApi.setPaused(false)`);await pause(250);
 checks.playback_advanced=(await evaluate('previewApi.getState()')).seconds>0;if(!checks.playback_advanced)throw new Error('Playback not advancing');
 await evaluate('previewApi.setPaused(true)');
 await fs.writeFile(path.join(cache,'browser-checks.json'),JSON.stringify(checks,null,2));
 console.log(JSON.stringify({ok:true,snapshots:checks.frames.length,groups:checks.groups,projection_return:true,playback_advanced:true,viewport:checks.viewport}));
} finally { ws.close();proc.kill();server.close(); }
