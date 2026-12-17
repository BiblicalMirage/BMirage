/* Contradictions · பைபிள் முரண்பாடுகள் — interactive section.
   data/contra.js  -> window.CONTRA = {topics:[...], items:[...]}
   data/cv/<topic>.js -> window.CV[ref] = {en:"…", te:"…", p:<1881 pdf page>}  (loaded per topic)
   routes: #  (home) · #t=<topic> · #i=<item> · #q=<search>                                   */
(function(){
const C=window.CONTRA||{topics:[],items:[]}, TP={}, IT={};
C.topics.forEach(t=>TP[t.id]=t); C.items.forEach(it=>IT[it.id]=it);
window.CV=window.CV||{};
let lang=store.get('blang','te'), font=store.get(FKEY,F0), kindF=store.get('ckind',''), view={};
buildNav('contra',{native:true});
$('#teBtn').onclick=()=>setLang(lang==='te'?'en':'te');
document.addEventListener('tefont',e=>{font=e.detail;route()});
const main=$('#main');
const T=(te,en)=>lang==='en'?en:lang==='te'?te:`${te} · ${en}`;
const TB=(te,en,tag='p')=>lang==='both'?`<${tag} lang="te" class="tef">${te}</${tag}><${tag} lang="en" class="en2">${en}</${tag}>`:lang==='te'?`<${tag} lang="te" class="tef">${te}</${tag}>`:`<${tag} lang="en">${en}</${tag}>`;
const K={contradiction:['⚔','முரண்பாடு','Contradiction'],absurdity:['🌀','அபத்தம்','Absurdity'],science:['🔬','அறிவியல் பிழை','Scientific error'],
  history:['🏛','வரலாற்றுச் சிக்கல்','Historical problem'],morality:['⚖','நெறிச் சிக்கல்','Moral problem'],prophecy:['🔮','நிறைவேறாத தீர்க்கதரிசனம்','Failed prophecy'],other:['❔','பிற கேள்வி','Other question']};
const kb=k=>{const x=K[k]||K.other;return `<span class="ckind k-${k}">${x[0]} ${T(x[1],x[2])}</span>`};
const pf=()=>font==='Mallanna'?'mallanna':'mandali';
const pdf=(id,l)=>pdfPath('contradictions',id,l,pf());
function setLang(l){lang=l;store.set('blang',l);route()}

/* ---------- search ---------- */
const norm=s=>String(s||'').toLowerCase().replace(/[​-‍]/g,'').replace(/[.,;:!?()"'’“”·—–-]/g,' ').replace(/\s+/g,' ').trim();
const TEB=window.TE_BOOKS||[];
C.items.forEach(it=>{
  const refs=it.sides.flatMap(s=>s.refs);
  it._s=norm([it.title_te,it.title_en,it.ex_te,it.ex_en,it.q_te,it.q_en,...it.sides.flatMap(s=>[s.te,s.en]),...refs,...refs.map(teRef),TP[it.t]?.title_te,TP[it.t]?.title_en,(K[it.k]||[]).slice(1).join(' ')].join(' '));
});
function teRef(r){const p=parseRef(r);if(!p)return r;const i=(window.EN_BOOKS||[]).indexOf(p.book);return i<0?r:r.replace(p.book,TEB[i])}
function search(q){const w=norm(q).split(' ').filter(Boolean);if(!w.length)return[];return C.items.filter(it=>(!kindF||it.k===kindF)&&w.every(x=>it._s.includes(x)))}

/* ---------- verses ---------- */
function loadTopic(id,cb){if(TP[id]._ld) return cb(); const s=document.createElement('script'); s.src=`data/cv/${id}.js?v=${C.v||''}`; s.onload=()=>{TP[id]._ld=1;cb()}; s.onerror=()=>{toast('Could not load verses');cb()}; document.head.append(s)}
function verse(r){
  const v=CV[r]||{}, u=bibleUrls(r)||{}, p=parseRef(r);
  const cmp=`https://www.biblegateway.com/passage/?search=${encodeURIComponent(r)}&version=KJV;NIV`;
  const head=`<div class="vr"><b class="notranslate" translate="no">${esc(lang==='en'?r:lang==='te'?teRef(r):teRef(r)+' · '+r)}</b><span class="vl">
     <a href="${u.en}" target="_blank" rel="noopener" title="KJV on Bible Gateway">Bible Gateway ↗</a>
     <a href="${cmp}" target="_blank" rel="noopener" title="${T('பழைய (KJV) vs புதிய (NIV) ஆங்கில மொழிபெயர்ப்புகள் அருகருகே','Old (KJV) vs new (NIV) English side by side')}">KJV ⇄ NIV ↗</a>
     <a class="tel" href="${u.te}" target="_blank" rel="noopener" title="நவீன தமிழ் பைபிள் — Sajeeva Vahini">சஜீவ வாஹினி ↗</a>
     ${v.p?`<button class="old81" data-p="${v.p}" data-r="${esc(r)}" title="${T('பழைய தமிழ் பைபிள் (1914) மூலப் பக்கம்','Page of the old Tamil Bible (1914)')}">📜 ${OLDBIB.year} ${T('பக்கம்','page')}</button>`:''}</span></div>`;
  const en=v.en?`<p class="ven">${esc(v.en)}</p>`:'', te=(v.te?`<p lang="${RL}" class="vte tef">${v.m?`<small class="vtag">📜 ${OLDBIB.year}</small> `:''}${esc(v.te)}</p>`:'')+(v.m?`<p lang="${RL}" class="vte vmod tef"><small class="vtag">BSI</small> ${esc(v.m)}</p>`:'');
  return `<div class="vbox">${head}${lang==='en'?en:lang==='te'?te:te+en}${v.cut?`<div class="muted small">… ${T('மீதமுள்ள வசனங்களை மேலே உள்ள இணைப்புகளில் படியுங்கள்','read the rest with the links above')}</div>`:''}</div>`;
}

/* ---------- item card ---------- */
function card(it,n,full){
  const sides=it.sides.map((s,i)=>`<div class="cside"><div class="cslab">${it.sides.length>1?String.fromCharCode(65+i):'📖'}</div>
     <div class="csbody">${s.te||s.en?TB(esc(s.te),esc(s.en),'h4'):''}${full?s.refs.map(verse).join(''):`<div class="refline">${s.refs.map(r=>`<span class="notranslate" translate="no">${esc(lang==='en'?r:teRef(r))}</span>`).join(' · ')}</div>`}</div></div>`).join(it.sides.length>1?'<div class="cvs">VS</div>':'');
  const share=encodeURIComponent(`${lang==='en'?it.title_en:it.title_te}\n${lang==='en'?it.q_en:it.q_te}\n${location.href.split('#')[0]}#i=${it.id}`);
  return `<article class="ccard card" id="${it.id}" style="--c:${TP[it.t]?.color||'var(--accent)'}">
   <div class="chead"><span class="cnum">${n}</span>${kb(it.k)}<span class="muted small">${esc(T(TP[it.t]?.title_te,TP[it.t]?.title_en))}</span></div>
   <h3>${TB(esc(it.title_te),esc(it.title_en),'span')}</h3>
   <div class="csides ${it.sides.length>1?'two':''}">${sides}</div>
   ${it.ex_te||it.ex_en?`<div class="cex"><b>💡 ${T('விஷயம் என்ன?','What is the problem?')}</b>${TB(esc(it.ex_te),esc(it.ex_en))}</div>`:''}
   ${it.tr_te||it.tr_en?`<div class="ctr"><b>🔁 ${T('பழைய vs புதிய மொழிபெயர்ப்புகள்','Old vs new translations')}</b>${TB(esc(it.tr_te),esc(it.tr_en))}</div>`:''}
   <div class="cq"><b>❓ ${T('தர்க்கக் கேள்வி','Logical question')}</b>${TB(esc(it.q_te),esc(it.q_en))}</div>
   <div class="cact">${full?'':`<a class="btn ghost sm" href="#i=${it.id}">📖 ${T('வசனங்களைப் படியுங்கள்','Read the verses')}</a>`}
     <button class="btn ghost sm" data-copy="${it.id}">🔗 ${T('இணைப்பு','Link')}</button>
     <a class="btn ghost sm" href="https://wa.me/?text=${share}" target="_blank" rel="noopener">🟢 WhatsApp</a></div>
  </article>`;
}

/* ---------- tools ---------- */
const langSw=()=>`<div class="lsw notranslate" translate="no" role="group" aria-label="Language"><button data-l="te" class="${lang==='te'?'on':''}">தமிழ்</button><button data-l="en" class="${lang==='en'?'on':''}">English</button><button data-l="both" class="${lang==='both'?'on':''}">இரண்டும் · Both</button></div>`;
const fontSw=()=>RL!=='te'?'':`<div class="lsw notranslate" translate="no" role="group" aria-label="Tamil font"><button data-f="Mandali" class="${font==='Mandali'?'on':''}" style="font-family:Mandali">நோட்டோ</button><button data-f="Mallanna" class="${font==='Mallanna'?'on':''}" style="font-family:Mallanna">சங்கம்</button></div>`;
const dls=id=>`<a class="btn sm" href="${pdf(id,'te')}" download>⬇ தமிழ் PDF</a><a class="btn sm" href="${pdf(id,'en')}" download>⬇ English PDF</a><a class="btn sm" href="${pdf(id,'both')}" download>⬇ இரண்டும் / Both</a>`;
const kindChips=()=>`<div class="kchips">${['',...Object.keys(K)].map(k=>`<button data-k="${k}" class="${kindF===k?'on':''}">${k?K[k][0]+' '+T(K[k][1],K[k][2]):T('அனைத்தும்','All')} <small>${C.items.filter(i=>!k||i.k===k).length}</small></button>`).join('')}</div>`;
function wire(){
  main.querySelectorAll('[data-l]').forEach(b=>b.onclick=()=>setLang(b.dataset.l));
  main.querySelectorAll('[data-f]').forEach(b=>b.onclick=()=>{font=b.dataset.f;applyFont(font);const fs=$('#fontSel');if(fs)fs.value=font;route()});
  main.querySelectorAll('[data-k]').forEach(b=>b.onclick=()=>{kindF=b.dataset.k;store.set('ckind',kindF);route()});
  main.querySelectorAll('[data-copy]').forEach(b=>b.onclick=()=>{const url=location.href.split('#')[0]+'#i='+b.dataset.copy;(navigator.clipboard?navigator.clipboard.writeText(url):Promise.reject()).then(()=>toast(T('இணைப்பு நகலெடுக்கப்பட்டது','Link copied')),()=>prompt('Copy:',url))});
  main.querySelectorAll('.old81').forEach(b=>b.onclick=()=>OLDBIB.img?viewer(+b.dataset.p,b.dataset.r):window.open(OLDBIB.view(+b.dataset.p),'_blank','noopener'));
  const q=$('#cq'); if(q){micify(q); let t; q.oninput=()=>{clearTimeout(t);t=setTimeout(()=>{history.replaceState(null,'',q.value.trim()?'#q='+encodeURIComponent(q.value.trim()):'#');showResults(q.value)},250)}}
  const rnd=$('#rnd'); if(rnd) rnd.onclick=()=>{const p=kindF?C.items.filter(i=>i.k===kindF):C.items;location.hash='i='+p[Math.floor(Math.random()*p.length)].id};
  finishPage();
}

/* ---------- 1881 page viewer ---------- */
function viewer(p,r){
  let z=1; const d=document.createElement('div'); d.className='v81'; d.setAttribute('role','dialog');
  const draw=()=>{d.innerHTML=`<div class="v81bar"><b>📜 பழைய தமிழ் பைபிள் (1914) · ${esc(teRef(r))} · ${T('பக்கம்','page')} ${p}</b><span style="flex:1"></span>
    <button data-a="prev">◀ ${T('முந்தைய பக்கம்','Prev')}</button><button data-a="next">${T('அடுத்த பக்கம்','Next')} ▶</button><button data-a="zo">−</button><button data-a="zi">+</button>
    <a href="${OLDBIB.view(p)}" target="_blank" rel="noopener">archive.org ↗</a><button data-a="x">✕</button></div>
    <div class="v81sc"><img src="${OLDBIB.img(p)}" style="width:${Math.round(z*100)}%;max-width:${Math.round(z*900)}px" alt="old Tamil Bible (1914) page ${p}"><div class="muted small">${T('வசனம் இந்தப் பக்கத்தில் இல்லையென்றால் ◀ ▶ அழுத்துங்கள். பக்கம் ஏற சில நொடிகள் ஆகலாம் (archive.org).','If the verse is not on this page, use ◀ ▶. The page loads from archive.org and may take a few seconds.')}</div></div>`;
    d.querySelectorAll('[data-a]').forEach(b=>b.onclick=()=>{const a=b.dataset.a; if(a==='x') return d.remove(); if(a==='prev'&&p>1)p--; if(a==='next'&&p<OLDBIB.max)p++; if(a==='zi')z=Math.min(2.5,z+.25); if(a==='zo')z=Math.max(.5,z-.25); draw()})};
  draw(); d.onclick=e=>{if(e.target===d) d.remove()}; document.addEventListener('keydown',function k(e){if(!document.body.contains(d))return document.removeEventListener('keydown',k); if(e.key==='Escape')d.remove(); if(e.key==='ArrowRight'){p++;draw()} if(e.key==='ArrowLeft'&&p>1){p--;draw()}});
  document.body.append(d);
}

/* ---------- pages ---------- */
function home(q){
  document.title='பைபிள் முரண்பாடுகள் · Bible Contradictions — Biblical Mirage';
  const n=C.items.length;
  main.innerHTML=`<section class="hero chero"><div class="muted notranslate" translate="no" style="color:var(--te)">பைபிள் முரண்பாடுகள் · Bible Contradictions</div>
   <h1 class="tef">${T('பைபிள் முரண்பாடுகள் & அபத்தங்கள்','Bible Contradictions & Absurdities')}</h1>
   <p class="lead">${T(`${n} கேள்விகள், ${C.topics.length} தலைப்புகள் — ஒவ்வொரு வசனமும் KJV ஆங்கிலம், நவீன தமிழ் பைபிள், பழைய தமிழ் பைபிள் (1914) மூலப் பக்கத்துடன். Bible Gateway, சஜீவ வாஹினியில் நீங்களே சரிபாருங்கள்.`,`${n} questions in ${C.topics.length} topics — every verse with the KJV, the modern Tamil Bible and the old Tamil Bible (1914). Check them yourself on Bible Gateway and Sajeeva Vahini.`)}</p>
   <div class="csearch"><input class="search" id="cq" type="search" value="${esc(q||'')}" placeholder="${T('தேடுங்கள்: சொல், பெயர், வசனம் (எ.கா: யூதாஸ், Goliath, மத்தேயு 27)…','Search: word, name or verse (e.g. Judas, கோலியாத், Matthew 27)…')}" aria-label="Search contradictions"></div>
   ${kindChips()}
   <div class="ptools">${langSw()}${fontSw()}<button class="btn ghost sm" id="rnd">🎲 ${T('சீரற்ற கேள்வி','Random question')}</button><span style="flex:1"></span>${dls('all')}</div></section>
   <div id="res"></div>
   <h2 class="sech">${T('தலைப்புகள்','Topics')}</h2>
   <div class="tgrid">${C.topics.map(t=>{const its=C.items.filter(i=>i.t===t.id&&(!kindF||i.k===kindF));return `<a class="tcard card" href="#t=${t.id}" style="--c:${t.color}">
     <div class="ti">${t.icon}</div><div><b>${TB(esc(t.title_te),esc(t.title_en),'span')}</b><div class="muted small">${its.length} ${T('கேள்விகள்','questions')}</div></div></a>`}).join('')}</div>`;
  wire(); if(q) showResults(q);
}
function showResults(q){
  const box=$('#res'); if(!box) return; const r=search(q);
  if(!norm(q)){box.innerHTML='';return}
  box.innerHTML=`<h2 class="sech">🔎 ${r.length} ${T('முடிவுகள்','results')}</h2>${r.length?'':`<p class="muted">${T('எதுவும் கிடைக்கவில்லை. வேறு சொல்லை முயலுங்கள்.','Nothing found. Try another word.')}</p>`}${r.slice(0,60).map((it,i)=>card(it,i+1,false)).join('')}${r.length>60?`<p class="muted">${T('முதல் 60 காட்டப்படுகின்றன — இன்னும் துல்லியமாகத் தேடுங்கள்.','Showing the first 60 — refine your search.')}</p>`:''}`;
  box.querySelectorAll('[data-copy]').forEach(b=>b.onclick=()=>{const url=location.href.split('#')[0]+'#i='+b.dataset.copy;navigator.clipboard&&navigator.clipboard.writeText(url);toast('Link copied')});
}
function topic(id,focus){
  const t=TP[id]; if(!t) return home();
  document.title=`${t.title_te} · ${t.title_en} — Biblical Mirage`;
  main.innerHTML=`<div class="muted" style="padding-top:20px">⏳</div>`;
  loadTopic(id,()=>{
    const its=C.items.filter(i=>i.t===id&&(!kindF||i.k===kindF||i.id===focus)); const ix=C.topics.indexOf(t);
    main.innerHTML=`<section class="hero chero" style="--c:${t.color}"><a href="#" class="muted">← ${T('அனைத்துத் தலைப்புகள்','All topics')}</a>
      <h1 class="tef">${t.icon} ${T(esc(t.title_te),esc(t.title_en))}</h1>${TB(esc(t.intro_te),esc(t.intro_en))}
      ${kindChips()}<div class="ptools">${langSw()}${fontSw()}<span style="flex:1"></span>${dls(id)}</div></section>
      ${its.map((it,i)=>card(it,i+1,true)).join('')}
      <div class="tnav">${ix>0?`<a class="btn ghost" href="#t=${C.topics[ix-1].id}">← ${esc(T(C.topics[ix-1].title_te,C.topics[ix-1].title_en))}</a>`:'<span></span>'}${ix<C.topics.length-1?`<a class="btn ghost" href="#t=${C.topics[ix+1].id}">${esc(T(C.topics[ix+1].title_te,C.topics[ix+1].title_en))} →</a>`:''}</div>`;
    wire();
    if(focus){const e=document.getElementById(focus); if(e){e.scrollIntoView({block:'start'}); e.classList.add('flash')}} else scrollTo(0,0);
  });
}
function route(){
  const h=decodeURIComponent(location.hash.slice(1));
  if(h.startsWith('t=')) return topic(h.slice(2));
  if(h.startsWith('i=')){const it=IT[h.slice(2)]; if(it) return topic(it.t,it.id)}
  home(h.startsWith('q=')?h.slice(2):'');
}
addEventListener('hashchange',route); route();
})();
