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
 await tab('Emulation.setDeviceMetricsOverride',{width:1440,height:1000,deviceScaleFactor:1,mobile:false});
 await tab('Page.navigate',{url:pathToFileURL(path.join(root,'index.html')).href});
 await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+15000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(window.previewApi?.ready)resolve(true);else if(Date.now()>end)reject('Not ready');else setTimeout(poll,50);};poll();})`);
 await evaluate('previewApi.setPaused(true);previewApi.setTime(0)');
 const manifest=JSON.parse(await fs.readFile(path.join(root,'manifest.json'),'utf8'));
 const checks={file_url_ready:true,projection_return:true,frames:[],viewport:await evaluate('({width:innerWidth,scrollWidth:document.documentElement.scrollWidth,height:innerHeight,scrollHeight:document.documentElement.scrollHeight})')};
 if(checks.viewport.scrollWidth>1440)throw new Error('Horizontal overflow');
 const canvases=`[...document.querySelectorAll('canvas')].map(c=>c.toDataURL('image/png'))`;
 for(const t of [0,.5,1.1]){
  await evaluate(`previewApi.setTime(${t});previewApi.setProjection('2:1')`);
  const before=await evaluate(canvases);
  await evaluate(`previewApi.setProjection('4:3');previewApi.setProjection('2:1')`);
  if(JSON.stringify(before)!==JSON.stringify(await evaluate(canvases)))throw new Error('Projection return pixels differ');
 }
 for(const [projection,slug] of [['2:1','2x1'],['4:3','4x3']]){
  await evaluate(`previewApi.setProjection('${projection}')`);
  const dir=path.join(cache,'frames',slug);await fs.mkdir(dir,{recursive:true});let time=0;
  const idle=manifest.items[0];
  for(let i=0;i<idle.frameCount;i++){
   await evaluate(`previewApi.setTime(${(time+1)/1000})`);
   const state=await evaluate('previewApi.getState()');
   if(state.items.some(x=>x.frame_index!==i))throw new Error('Wrong animation frame');
   if(new Set(state.items.map(x=>x.scale)).size!==1)throw new Error('Unequal normal card scales');
   checks.frames.push({projection,index:i,state});
   const pngs=await evaluate(canvases);
   for(let c=0;c<pngs.length;c++)await fs.writeFile(path.join(dir,`${c}-${String(i).padStart(3,'0')}.png`),Buffer.from(pngs[c].split(',')[1],'base64'));
   if(i===0){const shot=await tab('Page.captureScreenshot',{format:'png'});await fs.writeFile(path.join(cache,`preview-${slug}.png`),Buffer.from(shot.data,'base64'));}
   time+=idle.durationsMs[i];
  }
 }
 const normalScale=(await evaluate('previewApi.getState()')).items[2].scale;
 await evaluate(`document.querySelectorAll('.enlarge')[2].click()`);await pause(100);
 checks.enlarge_increases_scale=(await evaluate('previewApi.getState()')).items[2].scale>normalScale;
 if(!checks.enlarge_increases_scale)throw new Error('Enlarge does not increase scale');
 await evaluate(`document.querySelectorAll('.enlarge')[2].click()`);await pause(100);
 await evaluate('previewApi.setTime(0);previewApi.setPaused(false)');await pause(250);
 checks.playback_advanced=(await evaluate('previewApi.getState()')).seconds>0;
 if(!checks.playback_advanced)throw new Error('Playback not advancing');
 await evaluate('previewApi.setPaused(true)');
 await fs.writeFile(path.join(cache,'browser-checks.json'),JSON.stringify(checks,null,2));
 console.log(JSON.stringify({ok:true,states:checks.frames.length,projection_return:true,playback_advanced:true,viewport:checks.viewport}));
} finally { ws.close();proc.kill();server.close(); }
