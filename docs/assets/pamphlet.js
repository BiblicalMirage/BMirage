/* Pamphlets: index (window.PAMPHLET_ID undefined) or one topic page. Native Telugu/English (no machine translation). */
(function(){
const P=window.PAMPHLETS||[], ID=window.PAMPHLET_ID;
let lang=store.get('plang', TE.on?'te':'en');   // 'en' | 'te' | 'both'
const LBL={en:{series:'Questions from the Bible',q:'Question',dl:'Download pamphlet (PDF)',dlen:'English PDF',dlte:'తెలుగు PDF',think:'Think about it!',open:'Open your own Bible and read it yourself.',all:'All pamphlets',prev:'Previous',next:'Next',pts:'questions',read:'Read',copy:'Copy link',listen:'Listen',kjv:'Verses: King James Version (KJV), word for word.'},
           te:{series:'బైబిల్ నుండి ప్రశ్నలు',q:'ప్రశ్న',dl:'కరపత్రం డౌన్‌లోడ్ (PDF)',dlen:'English PDF',dlte:'తెలుగు PDF',think:'ఆలోచించండి!',open:'మీ సొంత బైబిల్ తెరిచి మీరే చదవండి.',all:'అన్ని కరపత్రాలు',prev:'ముందుది',next:'తరువాతిది',pts:'ప్రశ్నలు',read:'చదవండి',copy:'లింక్ కాపీ',listen:'వినండి',kjv:'వచనాలు: తెలుగు బైబిల్ (BSI పాత అనువాదం), యథాతథంగా.'}};
const L=()=>LBL[lang==='en'?'en':'te'];
buildNav('pamphlets',{native:true});
const tb=$('#teBtn');
function langUI(){ tb.textContent=lang==='te'?'A English':'అ తెలుగు'; tb.classList.toggle('on',lang==='te'); document.documentElement.lang=lang==='te'?'te':'en';
  $$('.lsw button').forEach(b=>b.classList.toggle('on',b.dataset.l===lang)); }
tb.onclick=()=>setLang(lang==='te'?'en':'te');
function setLang(l){lang=l;store.set('plang',l);render()}
const main=$('#main');
const pdf=(t,l)=>pdfPath('pamphlets',t.id,l);
const tx=(t,k)=>lang==='both'?`<span class="en">${esc(t[k+'_en'])}</span><span class="te">${esc(t[k+'_te'])}</span>`:esc(t[k+'_'+(lang==='en'?'en':'te')]);
const lsw=()=>`<div class="lsw notranslate" translate="no" role="group" aria-label="Language"><button data-l="en">English</button><button data-l="te">తెలుగు</button><button data-l="both">Both · రెండూ</button></div>`;

function verses(p){
  const one=l=>p.verses[l].map(x=>{const u=bibleUrls(x.q)||{};
    return `<div class="pv"><div class="pr"><b>${esc(x.ref)}</b><span><a class="tel" href="${u.te}" target="_blank" rel="noopener" title="Sajeeva Vahini — modern Telugu Bible">సజీవ వాహిని ↗</a><a href="${u.en}" target="_blank" rel="noopener" title="Bible Gateway — KJV">Bible Gateway ↗</a></span></div><p lang="${l}">${x.v.map(([n,t])=>`<sup>${n}</sup>${esc(t)}`).join(' ')}</p></div>`}).join('');
  return lang==='both'?`<div class="two"><div>${one('te')}</div><div>${one('en')}</div></div>`:one(lang);
}
function cardHTML(t){return `<div class="card pcard" style="--c:${t.color}">
     <a class="top" href="pamphlet_${t.id}.html"><span class="pn">${t.num?String(t.num).padStart(2,'0'):'NT'}</span><h3>${tx(t,'title')}</h3><div class="ps">${tx(t,'subtitle')}</div></a>
     <div class="pbody"><div class="muted" style="font-size:.85em">${t.points?t.points.length+' '+L().pts:(t.count||'')}</div>
     <div class="pact"><a class="btn" href="pamphlet_${t.id}.html">${L().read} →</a>${t.nopdf?`<a class="btn ghost" href="javascript:print()">🖨 Print</a>`:`<a class="btn ghost" href="${pdf(t,'te')}" download>⬇ తెలుగు PDF</a><a class="btn ghost" href="${pdf(t,'en')}" download>⬇ English PDF</a>`}</div></div></div>`}
let pcat=(location.hash.match(/^#cat-(\w+)/)||[])[1]||store.get('pcat','all');
function renderIndex(){
  document.title='Pamphlets — Biblical Mirage';
  const C=window.PCATS||[], NT=window.PNT;
  const catName=c=>lang==='en'?c.en:lang==='te'?c.te:`${c.en} · ${c.te}`;
  const byId=Object.fromEntries(P.map(t=>[t.id,t]));
  const total=P.length+(NT?1:0);
  const groups=C.filter(c=>pcat==='all'||pcat===c.id).map(c=>{
    const items=c.topics.map(id=>byId[id]).filter(Boolean); if(c.id==='jesus'&&NT) items.unshift(NT);
    return `<section class="pcat" id="cat-${c.id}"><h2>${c.icon} ${esc(catName(c))} <span class="muted">· ${items.length}</span></h2><div class="pgrid">${items.map(cardHTML).join('')}</div></section>`}).join('');
  const B=window.BOOTHULU, bcat={id:'boothulu',en:'Bible Boothulu',te:'బైబిల్ బూతులు',icon:'🔞'};
  const bHTML=B&&(pcat==='all'||pcat==='boothulu')?`<section class="pcat" id="cat-boothulu"><h2>🔞 ${esc(catName(bcat))} <span class="muted">· ${B.length}</span></h2><p class="muted"><a href="boothulu.html">${lang==='en'?'Open the section':'విభాగం తెరవండి'} →</a></p><div class="pgrid">${B.map((b,i)=>`<div class="card pcard" style="--c:#5a1414"><a class="top" href="boothulu_${b.id}.html"><span class="pn">B${i+1}</span><h3>${esc(lang==='en'?b.title_en:b.title_te)}</h3><div class="ps">${b.items.length} ${lang==='en'?'passages':'భాగాలు'}</div></a><div class="pbody"><div class="pact"><a class="btn" href="boothulu_${b.id}.html">${L().read} →</a><a class="btn ghost" href="${pdfPath('boothulu',b.id,'te','mandali')}" download>⬇ తెలుగు</a><a class="btn ghost" href="${pdfPath('boothulu',b.id,'en')}" download>⬇ English</a><a class="btn ghost" href="${pdfPath('boothulu',b.id,'both','mandali')}" download>⬇ రెండూ</a></div></div></div>`).join('')}</div></section>`:'';
  const CX=window.CONTRA||(window.HUB&&window.HUB.topics&&{topics:window.HUB.topics.map(t=>Object.assign({title_en:t.en,title_te:t.te},t))}), cxcat={en:'Bible Contradictions',te:'బైబిల్ వైరుధ్యాలు'};
  const cHTML=CX&&(pcat==='all'||pcat==='contra')?`<section class="pcat" id="cat-contra"><h2>⚔ ${esc(catName(cxcat))} <span class="muted">· ${CX.topics.length}</span></h2><p class="muted"><a href="contradictions.html">${lang==='en'?'Open the interactive section':'ఇంటరాక్టివ్ విభాగం తెరవండి'} →</a></p><div class="pgrid">${CX.topics.map((t,i)=>`<div class="card pcard" style="--c:${t.color}"><a class="top" href="contradictions.html#t=${t.id}"><span class="pn">${t.icon}</span><h3>${esc(lang==='en'?t.title_en:t.title_te)}</h3><div class="ps">${t.n} ${lang==='en'?'questions':'ప్రశ్నలు'}</div></a><div class="pbody"><div class="pact"><a class="btn" href="contradictions.html#t=${t.id}">${L().read} →</a><a class="btn ghost" href="${pdfPath('contradictions',t.id,'te','mandali')}" download>⬇ తెలుగు</a><a class="btn ghost" href="${pdfPath('contradictions',t.id,'en')}" download>⬇ English</a><a class="btn ghost" href="${pdfPath('contradictions',t.id,'both','mandali')}" download>⬇ రెండూ</a></div></div></div>`).join('')}</div></section>`:'';
  main.innerHTML=`<section class="hero"><div class="muted notranslate" translate="no" style="color:var(--te)">కరపత్రాలు · Pamphlets</div>
   <h1>${lang==='en'?'Questions from the Bible':lang==='te'?'బైబిల్ నుండి ప్రశ్నలు':'Questions from the Bible · బైబిల్ నుండి ప్రశ్నలు'}</h1>
   <p class="lead">${lang==='en'?`${total} pamphlets in ${C.length} groups, each built on verses quoted straight from the Bible. Read them here in Telugu or English, or download print-ready PDFs in either language.`:lang==='te'?`${C.length} విభాగాలలో ${total} కరపత్రాలు — ప్రతి దానిలో బైబిల్ వచనాల నుండి నేరుగా వచ్చే ప్రశ్నలు. ఇక్కడ తెలుగు లేదా ఇంగ్లీషులో చదవండి, లేదా ముద్రణకు సిద్ధమైన PDFలను డౌన్‌లోడ్ చేసుకోండి.`:`${total} pamphlets in Telugu and English · ${total} కరపత్రాలు తెలుగు & ఇంగ్లీషులో`}</p>
   ${lsw()}</section>
   <nav class="ctabs" aria-label="Categories">${[
     {id:'all',icon:'📚',en:'All',te:'అన్నీ',n:total+(window.BOOTHULU?window.BOOTHULU.length:0)+(CX?CX.topics.length:0),c:'var(--accent)'},
     ...C.map((c,k)=>({id:c.id,icon:c.icon,en:c.en,te:c.te,n:c.topics.filter(id=>byId[id]).length+(c.id==='jesus'&&NT?1:0),c:(c.colors||[])[0]||['#7a1d1d','#1d4e7a','#6b2d7a','#1f6b4f','#8a4b0f','#344a7a','#7a5a12','#5a1f3d'][k%8]})),
     ...(CX?[{id:'contra',icon:'⚔',en:'Bible Contradictions',te:'బైబిల్ వైరుధ్యాలు',n:CX.topics.length,c:'#b42318'}]:[]),
     ...(window.BOOTHULU?[{id:'boothulu',icon:'🔞',en:'Bible Boothulu',te:'బైబిల్ బూతులు',n:window.BOOTHULU.length,c:'#5a1414'}]:[])
   ].map(t=>`<button data-c="${t.id}" class="${pcat===t.id?'on':''}" style="--tc:${t.c}"><span class="ci">${t.icon}</span><span class="cn"><b class="tef">${esc(lang==='en'?t.en:t.te)}</b>${lang==='both'?`<small>${esc(t.en)}</small>`:''}</span><span class="cc">${t.n}</span></button>`).join('')}</nav>
   ${groups}${cHTML}${bHTML}
   <footer class="foot">${esc(LBL.en.kjv)} · ${esc(LBL.te.kjv)}</footer>`;
  main.querySelectorAll('.ctabs button').forEach(b=>b.onclick=()=>{pcat=b.dataset.c;store.set('pcat',pcat);history.replaceState(null,'',pcat==='all'?location.pathname:'#cat-'+pcat);render();const n=$('.ctabs');if(n)scrollTo({top:n.getBoundingClientRect().top+scrollY-($('.top')?$('.top').offsetHeight:0)-8,behavior:'smooth'})});
}
function renderNT(){
  const t=window.PNT; if(!t){main.innerHTML='Not found';return}
  document.title=t['title_'+(lang==='en'?'en':'te')]+' — Pamphlets';
  main.style.setProperty('--c',t.color);
  const secName=k=>lang==='both'?`${esc(t.sections[k].te)} · ${esc(t.sections[k].en)}`:esc(t.sections[k][lang]);
  let cur='',k=0,body='';
  t.entries.forEach(e=>{ k++;
    if(e.sec!==cur){cur=e.sec; body+=`<h2 class="ntsec">${secName(cur)}</h2>`}
    body+=`<article class="card ppt" id="p${k}"><div class="ph"><span class="pnum">${k}</span><h2>${(lang==='en'?e.verses.en:e.verses.te).map(x=>esc(x.ref)).join(' · ')}</h2><button class="ibtn" data-copy="p${k}" title="${L().copy}">🔗</button></div>
      ${verses(e)}
      <div class="pq"><b>${lang==='en'?'Meaning':lang==='te'?'అర్థం':'అర్థం · Meaning'}</b>${lang==='both'?`<p lang="te">${esc(e.meaning_te)}</p><p>${esc(e.meaning_en)}</p>`:`<p>${esc(e['meaning_'+lang])}</p>`}</div></article>`;
  });
  main.innerHTML=`<section class="pcover" style="--c:${t.color}"><div class="series notranslate" translate="no">${lang==='en'?t.kicker_en:t.kicker_te}</div>
     <h1>${tx(t,'title')}</h1><div class="sub">${tx(t,'intro')}</div></section>
   <div class="ptools">${lsw()}<span style="flex:1"></span>${t.nopdf?`<a class="btn ghost" href="javascript:print()">🖨 Print</a>`:`<a class="btn" href="${pdf(t,'te')}" download>⬇ తెలుగు PDF</a><a class="btn" href="${pdf(t,'en')}" download>⬇ English PDF</a>`}</div>
   ${body}
   <section class="pthink"><h2>${lang==='en'?esc(t.closing_title_en):lang==='te'?esc(t.closing_title_te):esc(t.closing_title_te+' · '+t.closing_title_en)}</h2>${lang==='both'?`<p lang="te">${esc(t.closing_te)}</p><p>${esc(t.closing_en)}</p>`:`<p>${esc(t['closing_'+lang])}</p>`}</section>
   <div class="pnav"><span></span><a class="card" href="pamphlets.html">☰ ${L().all}</a><span></span></div>`;
  main.querySelectorAll('[data-copy]').forEach(b=>b.onclick=()=>{const url=location.href.split('#')[0]+'#'+b.dataset.copy;(navigator.clipboard?navigator.clipboard.writeText(url):Promise.reject()).then(()=>toast('Link copied'),()=>prompt('Copy:',url))});
}
function renderTopic(){
  const i=P.findIndex(t=>t.id===ID), t=P[i]; if(!t){main.innerHTML='Not found';return}
  const prev=P[i-1], next=P[i+1];
  document.title=t['title_'+(lang==='en'?'en':'te')]+' — Pamphlets';
  main.style.setProperty('--c',t.color);
  main.innerHTML=`<section class="pcover" style="--c:${t.color}">
     <div class="series notranslate" translate="no">${lang==='both'?'Questions from the Bible · బైబిల్ నుండి ప్రశ్నలు':L().series} · ${String(t.num).padStart(2,'0')}${(()=>{const c=(window.PCATS||[]).find(c=>c.id===t.category);return c?`<a class="pcatchip" href="pamphlets.html#cat-${c.id}" style="color:#fff;text-decoration:none">${c.icon} ${esc(lang==='en'?c.en:c.te)}</a>`:''})()}</div>
     <h1>${tx(t,'title')}</h1><div class="sub">${tx(t,'subtitle')}</div>
     <blockquote>${lang!=='en'?`<p lang="te">“${esc(t.key.te.v.map(x=>x[1]).join(' '))}” <b>— ${esc(t.key.te.ref)}</b></p>`:''}${lang!=='te'?`<p>“${esc(t.key.en.v.map(x=>x[1]).join(' '))}” <b>— ${esc(t.key.en.ref)}</b></p>`:''}</blockquote>
   </section>
   <div class="ptools">${lsw()}<span style="flex:1"></span>
     ${t.nopdf?`<a class="btn ghost" href="javascript:print()">🖨 Print</a>`:`<a class="btn" href="${pdf(t,'te')}" download>⬇ తెలుగు PDF</a><a class="btn" href="${pdf(t,'en')}" download>⬇ English PDF</a>`}<button class="btn ghost" id="say">🔊 ${L().listen}</button></div>
   <div class="card pintro">${tx(t,'intro')}</div>
   ${t.points.map((p,k)=>`<article class="card ppt" id="p${k+1}">
     <div class="ph"><span class="pnum">${k+1}</span><h2>${tx(p,'head')}</h2><button class="ibtn" data-copy="p${k+1}" title="${L().copy}">🔗</button></div>
     ${verses(p)}
     <div class="pq"><b>${p.qlbl_en?'⚠ '+esc(lang==='en'?p.qlbl_en:lang==='te'?p.qlbl_te:p.qlbl_te+' · '+p.qlbl_en):'❓ '+(lang==='both'?'ప్రశ్న · Question':L().q)}</b>${lang==='both'?`<p lang="te">${esc(p.q_te)}</p><p>${esc(p.q_en)}</p>`:`<p>${esc(p['q_'+lang])}</p>`}</div>
   </article>`).join('')}
   <section class="pthink"><h2>${lang==='both'?'ఆలోచించండి! · Think about it!':L().think}</h2>${lang==='both'?`<p lang="te">${esc(t.think_te)}</p><p>${esc(t.think_en)}</p>`:`<p>${esc(t['think_'+lang])}</p>`}</section>
   <div class="pnav">${prev?`<a class="card" href="pamphlet_${prev.id}.html">← ${esc(prev['title_'+(lang==='en'?'en':'te')])}</a>`:'<span></span>'}<a class="card" href="pamphlets.html">☰ ${L().all}</a>${next?`<a class="card" href="pamphlet_${next.id}.html">${esc(next['title_'+(lang==='en'?'en':'te')])} →</a>`:'<span></span>'}</div>
   <footer class="foot">${lang!=='te'?esc(LBL.en.kjv):''} ${lang!=='en'?esc(LBL.te.kjv):''}</footer>`;
  $('#say').onclick=()=>{ if(speechSynthesis.speaking){speechSynthesis.cancel();return}
    const u=new SpeechSynthesisUtterance([...main.querySelectorAll('.pcover h1,.pintro,.ppt h2,.ppt .pv p,.pq p,.pthink p')].map(n=>n.textContent).join('. '));
    u.lang=lang==='en'?'en-US':RLS[RL].sp; const v=speechSynthesis.getVoices().find(x=>x.lang.startsWith(lang==='en'?'en':RL)); if(v)u.voice=v; else if(lang!=='en') toast('No Telugu voice on this device');
    u.rate=.95; speechSynthesis.speak(u); toast('🔊 — press again to stop'); };
  main.querySelectorAll('[data-copy]').forEach(b=>b.onclick=()=>{const url=location.href.split('#')[0]+'#'+b.dataset.copy;
    (navigator.clipboard?navigator.clipboard.writeText(url):Promise.reject()).then(()=>toast('Link copied'),()=>prompt('Copy:',url))});
}
function render(){ ID==='nt_original'?renderNT():ID?renderTopic():renderIndex(); main.querySelectorAll('.lsw button').forEach(b=>b.onclick=()=>setLang(b.dataset.l)); langUI(); finishPage();
  if(location.hash){const el=document.querySelector(location.hash); if(el) el.scrollIntoView();} }
addEventListener('hashchange',()=>{const m=location.hash.match(/^#cat-(\w+)/); if(m&&!ID){pcat=m[1]; store.set('pcat',pcat); render()}});
render();
})();
