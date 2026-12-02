// Every change in place must be visible: flips each data-toggle the way the player does and compares the pictures.
const {chromium}=require(require('path').join(__dirname,'../../../../../web/node_modules/playwright'));const path=require('path');
(async()=>{const b=await chromium.launch();let same=[],n=0;
for(const scheme of process.argv[2]==='dark'?['dark']:['light']){const p=await b.newPage({viewport:{width:1440,height:1200},colorScheme:scheme,reducedMotion:'reduce'});
await p.goto('file://'+path.join(__dirname,'index.html'));await p.waitForTimeout(800);await p.evaluate(()=>document.body.classList.add('all'));
const hs=await p.$$('.phn [data-toggle]');
for(const h of hs){const vis=await h.evaluate(e=>{const x=e.closest('.hid');if(x)x.style.display='block';e.scrollIntoView({block:'center',inline:'center'});const r=e.getBoundingClientRect();return {x:r.x-6,y:r.y-6,width:r.width+12,height:r.height+70,t:e.closest('figure').id.slice(1)+' '+e.className+' "'+e.textContent.trim().slice(0,36)+'"',one:e.dataset.toggle,on:e.classList.contains('on')};});
 n++;const clip={x:Math.max(0,vis.x),y:Math.max(0,vis.y),width:vis.width,height:vis.height};
 const a=await p.screenshot({clip});
 const st=await h.evaluate(n=>{const s=[];if(n.dataset.toggle==='one'){for(const q of n.parentElement.querySelectorAll(':scope>[data-toggle=one]')){s.push([q,q.className]);q.classList.remove('on');}n.classList.add('on');}else{s.push([n,n.className]);n.classList.toggle(n.classList.contains('tg')?'o':'on');}window.__s=s;});
 const c=await p.screenshot({clip});await p.evaluate(()=>window.__s.forEach(([q,k])=>q.className=k));
 if(a.equals(c)&&!(vis.one==='one'&&vis.on))same.push(vis.t);}}
console.log('toggles',n,'| no visible change',same.length+'\n'+same.join('\n'));await b.close();process.exit(same.length?1:0);})();