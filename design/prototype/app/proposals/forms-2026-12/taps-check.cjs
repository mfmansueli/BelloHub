// Hit test: node taps-check.cjs [list]. Fails on a tap that cannot be reached and on anything that looks like a tap and does not answer.
const {chromium}=require(require('path').join(__dirname,'../../../../../web/node_modules/playwright'));
const path=require('path');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:1200}});
await p.goto('file://'+path.join(__dirname,'index.html'));await p.waitForTimeout(900);
const r=await p.evaluate(()=>{document.body.classList.add('all');for(const h of document.querySelectorAll('.phn .hid'))h.style.display='block';
 const dead=[],cov=[],quiet=[];let to=0,tog=0,out=0;
 const LOOK='.btn,.tb,.cb,.ck,.opt,.plan,.tg,.srch,.fld,.rad,.seg span,.segv span,.stp i,.wk span,.mi,.ab,.al,.na,.na1,.tr,.vc,.pts,.sico,.cbt,.tabs span,.add,.news,.push,.hlk,.hls,.more,.orow,.rgc,.hact span,.sec em,.addr b,.cb0x';
 for(const e of document.querySelectorAll('[data-to],[data-toggle]')){const ph=e.closest('.phn');if(!ph){out++;continue;}if(e.closest('.cv'))continue;
  e.hasAttribute('data-to')?to++:tog++;
  const id=e.closest('figure').id.slice(1);e.scrollIntoView({block:'center',inline:'center'});const q=e.getBoundingClientRect();
  let hit=false;for(const fx of [.5,.12,.3,.7,.88])for(const fy of [.5,.15,.85]){const h=document.elementFromPoint(q.left+q.width*fx,q.top+q.height*fy);if(h&&h.closest('[data-to],[data-toggle]')===e)hit=true;}
  if(!hit||q.width<14||q.height<10)cov.push(id+' '+e.className+' "'+e.textContent.slice(0,30)+'"');}
 for(const f of document.querySelectorAll('figure.board')){const ph=f.querySelector('.phn');const id=f.id.slice(1);if(!ph){dead.push(id+' no phone');continue;}
  const acc=new Set();for(const c of ['--rt','--ac']){const t=document.createElement('i');t.style.color=getComputedStyle(ph).getPropertyValue(c);ph.append(t);acc.add(getComputedStyle(t).color);t.remove();}
  const dim=ph.querySelector('.dim');
  const under=e=>dim&&(e.compareDocumentPosition(dim)&Node.DOCUMENT_POSITION_FOLLOWING);
  for(const e of ph.querySelectorAll('*')){ if(e.closest('svg')&&e.tagName!=='svg')continue; if(under(e))continue;
   if(e.closest('[data-to],[data-toggle]'))continue; if(e.matches('.off,.dis,.dim')||e.closest('.off,.row.no'))continue;
   const kids=[...e.querySelectorAll('[data-to],[data-toggle]')].length;
   const own=[...e.childNodes].some(n=>n.nodeType===3&&n.textContent.trim());
   const t=e.textContent.trim().slice(0,40);
   let why='';
   if(e.matches(LOOK)&&!kids)why='looks';
   else if(e.tagName==='svg'){const u=e.querySelector('use')?.getAttribute('href')||'';if(/#i-(right|plus|x|more|trash|share|copy|grip|left|down|up)$/.test(u)&&!e.closest('.chip,.step,.toast,.okc,.nc,.tile,.ba,.line'))why='icon '+u;}
   else if(own&&acc.has(getComputedStyle(e).color)&&!e.closest('.chip,.tile,.prog,.pl,.appi,.okc,.hl'))why='accent text';
   else if(e.matches('.row,.qa,.card,.nc,.bfl,.bfa,.hero,.av,.hav,.step')&&!kids)quiet.push(id+' '+e.className+' "'+t+'"');
   if(why)dead.push(id+' '+why+' '+(e.className.baseVal??e.className)+' "'+t+'"');}
 }
 return {to,tog,out,cov,dead:[...new Set(dead)],quiet:[...new Set(quiet)]};});
console.log('taps that lead somewhere',r.to,'| change in place',r.tog,'| covered',r.cov.length,'| dead',r.dead.length,'| outside a phone',r.out);
console.log(r.cov.join('\n'));console.log(r.dead.join('\n'));
if(process.argv[2]==='list')console.log('QUIET\n'+r.quiet.join('\n'));
await b.close();process.exit(r.cov.length+r.dead.length+r.out?1:0);})();