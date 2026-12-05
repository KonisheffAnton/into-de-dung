// Capture only our local preview in a separate headless browser profile.
import fs from 'node:fs/promises';
import path from 'node:path';
import {pathToFileURL} from 'node:url';
import {spawn} from 'node:child_process';

const [root, cache, edge] = process.argv.slice(2);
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
  const evaluate=async expression=>{
    const r=await tab('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});
    if(r.exceptionDetails)throw new Error(JSON.stringify(r.exceptionDetails));
    return r.result.value;
  };
  const metrics=height=>tab('Emulation.setDeviceMetricsOverride',{width:1800,height,deviceScaleFactor:1,mobile:false});
  await metrics(760);
  await tab('Page.navigate',{url:pathToFileURL(path.join(root,'index.html')).href});
  await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+10000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(document.body?.dataset.ready==='true')resolve(true);else if(Date.now()>end)reject('Preview not ready');else setTimeout(poll,50);};poll();})`);
  const labels=await evaluate(`({title:document.querySelector('h1').textContent,labels:units.map(u=>u.label)})`);
  const expected=['Обычный · с камнем','A1 · кость','B3 · броня','C1 · броня и шлем','Воин'];
  if(labels.title!=='Костяные комплекты на плитках'||JSON.stringify(labels.labels)!==JSON.stringify(expected))throw new Error('Russian preview labels changed or are incorrectly encoded');
  const states={};
  for(const [key,button,height,file] of [
    ['2x1','p21',760,'map-2x1.png'],['4x3','p43',920,'map-4x3.png'],['switch','p21',760,'switch-check.png']]) {
    await metrics(height);
    states[key]=await evaluate(`document.getElementById('${button}').click();window.previewState`);
    const shot=await tab('Page.captureScreenshot',{format:'png',captureBeyondViewport:false,fromSurface:true});
    await fs.writeFile(path.join(root,file),Buffer.from(shot.data,'base64'));
  }
  if(states['4x3'].mode!=='4:3'||JSON.stringify(states['2x1'])!==JSON.stringify(states.switch))throw new Error('Projection return mismatch');
  await fs.writeFile(path.join(root,'browser-capture.json'),JSON.stringify({states,switchPass:true,labels},null,2)+'\n');
  console.log('Captured both projections and exact layout return through the actual buttons.');
} finally {
  await call('Browser.close').catch(()=>{});ws.close();
  if(proc.exitCode===null)proc.kill();
}
