// Capture only our local preview in a separate headless browser profile.
import fs from 'node:fs/promises';
import path from 'node:path';
import {pathToFileURL} from 'node:url';
import {spawn} from 'node:child_process';
import {createServer} from 'node:http';

const [root, cache, testRoot, edge] = process.argv.slice(2);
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
  const evaluate=async expression=>{
    const r=await tab('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});
    if(r.exceptionDetails)throw new Error(JSON.stringify(r.exceptionDetails));
    return r.result.value;
  };
  await tab('Emulation.setDeviceMetricsOverride',{width:1800,height:1100,deviceScaleFactor:1,mobile:false});
  await tab('Page.navigate',{url:pathToFileURL(path.join(root,'index.html')).href});
  await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+15000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(document.body?.dataset.ready==='true')resolve(true);else if(Date.now()>end)reject('Preview not ready');else setTimeout(poll,50);};poll();})`);
  const fileReady=true;
  await tab('Page.navigate',{url:`http://127.0.0.1:${server.address().port}/index.html`});
  await evaluate(`new Promise((resolve,reject)=>{const end=Date.now()+15000;const poll=()=>{if(document.body?.dataset.error)reject(document.body.dataset.error);else if(document.body?.dataset.ready==='true')resolve(true);else if(Date.now()>end)reject('Preview not ready');else setTimeout(poll,50);};poll();})`);
  const manifest=JSON.parse(await fs.readFile(path.join(root,'manifest.json'),'utf8'));
  const checks={file_url_assets_loaded:fileReady,groups:[],projection_return:[],frame_addressing:true,assets:[]};
  const sources=JSON.parse(await fs.readFile(path.join(root,'sources.json'),'utf8'));
  for(const item of sources){const bytes=await fs.readFile(path.join(root,item.copy));const {createHash}=await import('node:crypto');const actual=createHash('sha256').update(bytes).digest('hex');if(actual!==item.sha256)throw new Error('Asset hash mismatch: '+item.copy);checks.assets.push({copy:item.copy,sha256:actual});}
  if(manifest.groups.length!==1||manifest.groups[0].id!=='a1-dig'||manifest.groups[0].variants.map(v=>v.model).join('|')!=='A1 до|A1 после'||manifest.groups[0].source.model!=='Исходник A1')throw new Error('Preview row labels or contents');
  checks.labels=['Обычный','A1 до','A1 после','Исходник A1','Воин'];
  const canvasData=`Object.fromEntries([...document.querySelectorAll('canvas[data-group]')].map(c=>[c.dataset.group,c.toDataURL('image/png')]))`;
  await evaluate(`previewApi.setTime(997)`);
  for(const time of [0,997,2000,3000]) {
    await evaluate(`previewApi.setTime(${time});document.getElementById('p21').click()`);
    const first=await evaluate(canvasData);
    const s1=await evaluate('previewApi.getState()');
    await evaluate(`document.getElementById('p43').click()`);
    const s2=await evaluate('previewApi.getState()');
    await evaluate(`document.getElementById('p21').click()`);
    const second=await evaluate(canvasData);
    const s3=await evaluate('previewApi.getState()');
    if(JSON.stringify(first)!==JSON.stringify(second)||JSON.stringify(s1)!==JSON.stringify(s3)||s2.projection!=='4:3')throw new Error('Projection return failed at '+time);
    checks.projection_return.push({time_ms:time,passed:true});
  }
  for(const [projection,slug] of [['2:1','2x1'],['4:3','4x3']]) {
    await evaluate(`previewApi.setProjection('${projection}')`);
    for(const group of manifest.groups) {
      const dir=path.join(testRoot,'frames',`${group.id}-${slug}`);await fs.mkdir(dir,{recursive:true});
      let time=0;const frames=[];
      for(let index=0;index<33;index++) {
        const result=await evaluate(`(()=>{const s=previewApi.renderGroup('${group.id}',${time});return {state:s,png:document.querySelector('canvas[data-group="${group.id}"]').toDataURL('image/png')};})()`);
        if(JSON.stringify(result.state.frames)!==JSON.stringify([index,index,index,0,0]))throw new Error('Frame addressing: '+group.id+' '+index+' '+JSON.stringify(result.state));
        for(let actor=0;actor<5;actor++) {
          const layout=result.state.layout[actor];
          if(layout.scale!==(actor===4?1:.75))throw new Error('Scale '+group.id);
          if(JSON.stringify(layout.anchor)!==JSON.stringify([260+320*actor,projection==='2:1'?340:430]))throw new Error('Anchor '+group.id);
          const fi=actor>=3?0:index;
          if(JSON.stringify(layout.source_rect)!==JSON.stringify([fi%8*256,Math.floor(fi/8)*256,256,256]))throw new Error('Source rect '+group.id);
          if(layout.frame_index!==(actor>=3?0:index))throw new Error('Layout index '+group.id);
        }
        await fs.writeFile(path.join(dir,`${String(index).padStart(2,'0')}.png`),Buffer.from(result.png.split(',')[1],'base64'));
        if(index===12){await fs.mkdir(path.join(root,'stills'),{recursive:true});await fs.writeFile(path.join(root,'stills',`${group.id}-${slug}.png`),Buffer.from(result.png.split(',')[1],'base64'));}
        frames.push(result.state.frames);time+=group.variants[0].durations_ms[index];
      }
      checks.groups.push({id:group.id,projection,frames_checked:33,total_duration_ms:time});
      console.log('Captured '+group.id+' '+projection);
    }
  }
  await evaluate(`previewApi.setProjection('2:1');previewApi.setTime(0);previewApi.setPlaying(true)`);
  const before=await evaluate(canvasData);await pause(900);const after=await evaluate(canvasData);
  checks.playback_all_groups=Object.keys(before).length===1&&Object.keys(before).every(k=>before[k]!==after[k]);
  if(!checks.playback_all_groups)throw new Error('Playback not changing every board');
  await evaluate(`previewApi.setTime(997)`);
  checks.ui=await evaluate(`({title:document.querySelector('h1').textContent,canvasCount:document.querySelectorAll('canvas[data-group]').length,overflow:document.documentElement.scrollWidth>innerWidth,selects:[...document.querySelectorAll('select')].map(s=>({id:s.id,options:[...s.options].map(o=>o.value)})),links:[...document.querySelectorAll('a[href]')].map(a=>a.getAttribute('href'))})`);
  if(checks.ui.canvasCount!==1||checks.ui.overflow)throw new Error('UI layout');
  await evaluate(`previewApi.setTime(997);document.getElementById('restart').click()`);
  checks.restart=await evaluate(`({timeMs:previewApi.getState().timeMs,playing:previewApi.getState().playing})`);
  if(checks.restart.timeMs!==0||checks.restart.playing!==false)throw new Error('Restart did not reset the paused clock');
  await evaluate(`document.getElementById('play-toggle').click()`);
  checks.pause_play=await evaluate(`previewApi.getState().playing`);
  if(!checks.pause_play)throw new Error('Play control failed');
  await evaluate(`document.getElementById('play-toggle').click()`);
  checks.pause_pause=await evaluate(`previewApi.getState().playing`);
  if(checks.pause_pause)throw new Error('Pause control failed');
  await fs.writeFile(path.join(root,'browser-checks.json'),JSON.stringify(checks,null,2)+'\n');
  const shot=await tab('Page.captureScreenshot',{format:'png',captureBeyondViewport:false,fromSurface:true});
  await fs.writeFile(path.join(root,'gallery.png'),Buffer.from(shot.data,'base64'));
  console.log('PASS: one row, both projections, 66 frame addresses, exact return, live playback and asset hashes.');
} finally {
  await call('Browser.close').catch(()=>{});ws.close();
  if(proc.exitCode===null) {
    proc.kill();
    await new Promise(resolve=>proc.once('exit',resolve));
  }
  await new Promise(r=>server.close(r));
}
