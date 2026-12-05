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
  await tab('Emulation.setDeviceMetricsOverride',{width:1500,height:1500,deviceScaleFactor:1,mobile:false});
  await tab('Page.navigate',{url:pathToFileURL(path.join(root,'preview','index.html')).href});
  await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+10000;const poll=()=>{if(document.getElementById('model'))resolve(true);else if(Date.now()>end)reject('Gallery not ready');else setTimeout(poll,50);};poll();})`);
  const title=await evaluate(`document.querySelector('h1').textContent`);
  if(title!=='Костяные комплекты · анимационные пробы')throw new Error('Russian title mismatch');
  const out=path.join(root,'browser-checks');await fs.mkdir(out,{recursive:true});
  const groups=[];
  for(const model of ['A1','B3','C1'])for(const action of ['idle','death','dig']) {
    await evaluate(`document.getElementById('model').value='${model}';document.getElementById('action').value='${action}';document.getElementById('action').dispatchEvent(new Event('change'));true`);
    const state=await evaluate(`(async()=>{await Promise.all([...document.images].filter(x=>!x.hidden).map(x=>x.decode()));return {model:document.getElementById('model').value,action:document.getElementById('action').value,variants:document.querySelectorAll('.variant').length,images:[...document.images].filter(x=>!x.hidden).map(x=>({src:x.getAttribute('src'),width:x.naturalWidth,height:x.naturalHeight})),headings:[...document.querySelectorAll('.variant h3')].map(x=>x.textContent),links:[...document.querySelectorAll('a[href]')].filter(x=>!x.hidden).map(x=>x.getAttribute('href')),overflow:document.documentElement.scrollWidth>innerWidth};})()`);
    if(state.variants!==3||state.images.length!==4||state.overflow||state.images.some(x=>!x.width||!x.height))throw new Error('Incomplete gallery: '+model+'-'+action);
    for(const href of state.links)await fs.access(path.resolve(root,'preview',href));
    const before=await tab('Page.captureScreenshot',{format:'png',captureBeyondViewport:false,fromSurface:true});
    await pause(900);
    const after=await tab('Page.captureScreenshot',{format:'png',captureBeyondViewport:false,fromSurface:true});
    state.animated_pixels_changed=before.data!==after.data;
    if(!state.animated_pixels_changed)throw new Error('No visible animation delta: '+model+'-'+action);
    await fs.writeFile(path.join(out,model+'-'+action+'.png'),Buffer.from(after.data,'base64'));
    groups.push(state);
  }
  await fs.writeFile(path.join(out,'validation.json'),JSON.stringify({title,groups,all_nine_groups_passed:true},null,2)+'\n');
  console.log('All9 gallery choices rendered;27 variants, references, local links and animated pixel changes checked.');
} finally {
  await call('Browser.close').catch(()=>{});ws.close();
  if(proc.exitCode===null)proc.kill();
}
