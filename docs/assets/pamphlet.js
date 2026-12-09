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
const pdf=(t,l)=>`pamphlets/${t.id}_${l}.pdf`;
const tx=(t,k)=>lang==='both'?`<span class="en">${esc(t[k+'_en'])}</span><span class="te">${esc(t[k+'_te'])}</span>`:esc(t[k+'_'+(lang==='en'?'en':'te')]);
const lsw=()=>`<div class="lsw notranslate" translate="no" role="group" aria-label="Language"><button data-l="en">English</button><button data-l="te">తెలుగు</button><button data-l="both">Both · రెండూ</button></div>`;

function verses(p){
  const one=l=>p.verses[l].map(x=>{const u=bibleUrls(x.q)||{};
    return `<div class="pv"><div class="pr"><b>${esc(x.ref)}</b><span><a href="${u.en}" target="_blank" rel="noopener">EN ↗</a><a class="tel" href="${u.te}" target="_blank" rel="noopener">తెలుగు ↗</a></span></div><p lang="${l}">${x.v.map(([n,t])=>`<sup>${n}</sup>${esc(t)}`).join(' ')}</p></div>`}).join('');
  return lang==='both'?`<div class="two"><div>${one('te')}</div><div>${one('en')}</div></div>`:one(lang);
}
function renderIndex(){
  document.title='Pamphlets — Biblical Mirage';
  main.innerHTML=`<section class="hero"><div class="muted notranslate" translate="no" style="color:var(--te)">కరపత్రాలు · Pamphlets</div>
   <h1>${lang==='en'?'Questions from the Bible':lang==='te'?'బైబిల్ నుండి ప్రశ్నలు':'Questions from the Bible · బైబిల్ నుండి ప్రశ్నలు'}</h1>
   <p class="lead">${lang==='en'?`${P.length} pamphlets, each with ${P[0]?P[0].points.length:8} questions taken straight from the Bible. Read them here in Telugu or English, or download a print-ready tri-fold pamphlet (A4) in either language.`:lang==='te'?`${P.length} కరపత్రాలు — ప్రతి దానిలో బైబిల్ వచనాల నుండి నేరుగా వచ్చే ప్రశ్నలు. ఇక్కడ తెలుగు లేదా ఇంగ్లీషులో చదవండి, లేదా ముద్రణకు సిద్ధంగా ఉన్న A4 మూడు మడతల కరపత్రాన్ని డౌన్‌లోడ్ చేసుకోండి.`:`${P.length} pamphlets in Telugu and English · ${P.length} కరపత్రాలు తెలుగు & ఇంగ్లీషులో`}</p>
   ${lsw()}</section>
   <div class="pgrid">${P.map(t=>`<div class="card pcard" style="--c:${t.color}">
     <a class="top" href="pamphlet_${t.id}.html"><span class="pn">${String(t.num).padStart(2,'0')}</span><h3>${tx(t,'title')}</h3><div class="ps">${tx(t,'subtitle')}</div></a>
     <div class="pbody"><div class="muted" style="font-size:.85em">${t.points.length} ${L().pts}</div>
     <div class="pact"><a class="btn" href="pamphlet_${t.id}.html">${L().read} →</a><a class="btn ghost" href="${pdf(t,'te')}" download>⬇ తెలుగు PDF</a><a class="btn ghost" href="${pdf(t,'en')}" download>⬇ English PDF</a></div></div></div>`).join('')}</div>
   <footer class="foot">${esc(LBL.en.kjv)} · ${esc(LBL.te.kjv)}</footer>`;
}
function renderTopic(){
  const i=P.findIndex(t=>t.id===ID), t=P[i]; if(!t){main.innerHTML='Not found';return}
  const prev=P[i-1], next=P[i+1];
  document.title=t['title_'+(lang==='en'?'en':'te')]+' — Pamphlets';
  main.style.setProperty('--c',t.color);
  main.innerHTML=`<section class="pcover" style="--c:${t.color}">
     <div class="series notranslate" translate="no">${lang==='both'?'Questions from the Bible · బైబిల్ నుండి ప్రశ్నలు':L().series} · ${String(t.num).padStart(2,'0')}</div>
     <h1>${tx(t,'title')}</h1><div class="sub">${tx(t,'subtitle')}</div>
     <blockquote>${lang!=='en'?`<p lang="te">“${esc(t.key.te.v.map(x=>x[1]).join(' '))}” <b>— ${esc(t.key.te.ref)}</b></p>`:''}${lang!=='te'?`<p>“${esc(t.key.en.v.map(x=>x[1]).join(' '))}” <b>— ${esc(t.key.en.ref)}</b></p>`:''}</blockquote>
   </section>
   <div class="ptools">${lsw()}<span style="flex:1"></span>
     <a class="btn" href="${pdf(t,'te')}" download>⬇ తెలుగు PDF</a><a class="btn" href="${pdf(t,'en')}" download>⬇ English PDF</a><button class="btn ghost" id="say">🔊 ${L().listen}</button></div>
   <div class="card pintro">${tx(t,'intro')}</div>
   ${t.points.map((p,k)=>`<article class="card ppt" id="p${k+1}">
     <div class="ph"><span class="pnum">${k+1}</span><h2>${tx(p,'head')}</h2><button class="ibtn" data-copy="p${k+1}" title="${L().copy}">🔗</button></div>
     ${verses(p)}
     <div class="pq"><b>❓ ${lang==='both'?'ప్రశ్న · Question':L().q}</b>${lang==='both'?`<p lang="te">${esc(p.q_te)}</p><p>${esc(p.q_en)}</p>`:`<p>${esc(p['q_'+lang])}</p>`}</div>
   </article>`).join('')}
   <section class="pthink"><h2>${lang==='both'?'ఆలోచించండి! · Think about it!':L().think}</h2>${lang==='both'?`<p lang="te">${esc(t.think_te)}</p><p>${esc(t.think_en)}</p>`:`<p>${esc(t['think_'+lang])}</p>`}</section>
   <div class="pnav">${prev?`<a class="card" href="pamphlet_${prev.id}.html">← ${esc(prev['title_'+(lang==='en'?'en':'te')])}</a>`:'<span></span>'}<a class="card" href="pamphlets.html">☰ ${L().all}</a>${next?`<a class="card" href="pamphlet_${next.id}.html">${esc(next['title_'+(lang==='en'?'en':'te')])} →</a>`:'<span></span>'}</div>
   <footer class="foot">${lang!=='te'?esc(LBL.en.kjv):''} ${lang!=='en'?esc(LBL.te.kjv):''}</footer>`;
  $('#say').onclick=()=>{ if(speechSynthesis.speaking){speechSynthesis.cancel();return}
    const u=new SpeechSynthesisUtterance([...main.querySelectorAll('.pcover h1,.pintro,.ppt h2,.ppt .pv p,.pq p,.pthink p')].map(n=>n.textContent).join('. '));
    u.lang=lang==='en'?'en-US':'te-IN'; const v=speechSynthesis.getVoices().find(x=>x.lang.startsWith(lang==='en'?'en':'te')); if(v)u.voice=v; else if(lang!=='en') toast('No Telugu voice on this device');
    u.rate=.95; speechSynthesis.speak(u); toast('🔊 — press again to stop'); };
  main.querySelectorAll('[data-copy]').forEach(b=>b.onclick=()=>{const url=location.href.split('#')[0]+'#'+b.dataset.copy;
    (navigator.clipboard?navigator.clipboard.writeText(url):Promise.reject()).then(()=>toast('Link copied'),()=>prompt('Copy:',url))});
}
function render(){ ID?renderTopic():renderIndex(); main.querySelectorAll('.lsw button').forEach(b=>b.onclick=()=>setLang(b.dataset.l)); langUI(); finishPage();
  if(location.hash){const el=document.querySelector(location.hash); if(el) el.scrollIntoView();} }
render();
})();
