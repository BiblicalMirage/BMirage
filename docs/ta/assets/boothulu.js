/* Bible Aabaasam (பைபிள் ஆபாசங்கள்): Old Tamil Bible (1914) passages with KJV English, modern Tamil comparison and logical questions.
   index page: window.BOOTHULU_ID undefined; section page: window.BOOTHULU_ID = section id. */
(function(){
const S=window.BOOTHULU||[], ID=window.BOOTHULU_ID;
let lang=store.get('blang','te');          // 'te' | 'en' | 'both'
let font=store.get(FKEY,F0);
let onlyMiss=false;
let showImg=store.get('bimg2',true);
buildNav('boothulu',{native:true});
const tb=$('#teBtn'); tb.onclick=()=>setLang(lang==='te'?'en':'te');
function setLang(l){lang=l;store.set('blang',l);render()}
function setFont(f){font=f;applyFont(f);const fs=$('#fontSel');if(fs)fs.value=f;render()}
document.addEventListener('tefont',e=>{font=e.detail;render()});
const main=$('#main');
const links=it=>it.refs.map(r=>{const u=bibleUrls(r)||{};return `<a class="tel" href="${u.te}" target="_blank" rel="noopener" title="Sajeeva Vahini — தமிழ் பைபிள்">சஜீவ வாஹினி ↗</a><a href="${u.en}" target="_blank" rel="noopener" title="Bible Gateway — KJV">Bible Gateway ↗</a>`}).join('');
const modernBlock=it=>`<div class="pv mod"><div class="pr"><b>${T('நவீன தமிழ் பைபிள் (BSI, சஜீவ வாஹினி)','Modern Tamil Bible (Sajeeva Vahini)')}</b><span>${links(it)}</span></div><p lang="te" class="tef">${esc(it.modern_te||'')}</p></div>
  ${it.modern_diff_te||it.modern_diff_en?`<div class="bdiff ${it.missing_in_modern?'miss':''}"><b>${it.missing_in_modern?'⚠ ':''}${T('1914 vs நவீன பைபிள் — வேறுபாடுகள்','1914 vs modern Tamil Bible — differences')}</b>${lang==='both'?`<p lang="te" class="tef">${esc(it.modern_diff_te)}</p><p>${esc(it.modern_diff_en)}</p>`:`<p class="${lang==='te'?'tef':''}">${esc(lang==='en'?it.modern_diff_en:it.modern_diff_te)}</p>`}</div>`:''}`;
const T=(te,en)=>lang==='en'?en:lang==='te'?te:`${te} · ${en}`;
const pf=()=>font==='Mallanna'?'mallanna':'mandali';
const pdfs=(id)=>({te:pdfPath('boothulu',id,'te',pf()),en:pdfPath('boothulu',id,'en'),both:pdfPath('boothulu',id,'both',pf())});
function tools(id){const p=pdfs(id);return `<div class="ptools">
  <div class="lsw notranslate" translate="no" role="group" aria-label="Language"><button data-l="te" class="${lang==='te'?'on':''}">தமிழ்</button><button data-l="en" class="${lang==='en'?'on':''}">English</button><button data-l="both" class="${lang==='both'?'on':''}">இரண்டும் · Both</button></div>
  ${RL!=='te'?'':`<div class="lsw notranslate" translate="no" role="group" aria-label="Tamil font"><button data-f="Mandali" class="${font==='Mandali'?'on':''}" style="font-family:Mandali">நோட்டோ</button><button data-f="Mallanna" class="${font==='Mallanna'?'on':''}" style="font-family:Mallanna">சங்கம்</button></div>`}
  ${ID?`<button class="tog ${showImg?'on':''}" id="imgT">📜 ${T('1914 அச்சுப் பதிப்பைக் காட்டு','Show the 1914 page')}</button><button class="tog ${onlyMiss?'on':''}" id="missT">⚠ ${T('நவீன பைபிளில் நீக்கப்பட்டவை மட்டும்','Only passages cut in the modern Bible')}</button>`:''}
  <span style="flex:1"></span>
  <a class="btn" href="${p.te}" download>⬇ தமிழ் PDF</a><a class="btn" href="${p.en}" download>⬇ English PDF</a><a class="btn" href="${p.both}" download>⬇ இரண்டும் / Both PDF</a></div>`}
function wire(){
  main.querySelectorAll('[data-l]').forEach(b=>b.onclick=()=>setLang(b.dataset.l));
  main.querySelectorAll('[data-f]').forEach(b=>b.onclick=()=>setFont(b.dataset.f));
  const it=$('#imgT'); if(it) it.onclick=()=>{showImg=!showImg;store.set('bimg2',showImg);render()};
  const mt=$('#missT'); if(mt) mt.onclick=()=>{onlyMiss=!onlyMiss;render()};
  main.querySelectorAll('[data-copy]').forEach(b=>b.onclick=()=>{const url=location.href.split('#')[0]+'#'+b.dataset.copy;(navigator.clipboard?navigator.clipboard.writeText(url):Promise.reject()).then(()=>toast('Link copied'),()=>prompt('Copy:',url))});
}
const warn=()=>`<div class="bwarn">🔞 ${T('இந்தப் பகுதியில் வெளிப்படையான பாலியல் விஷயங்கள் உள்ளன.','This section contains explicit sexual content.')}</div>`;
function renderIndex(){
  document.title='பைபிள் ஆபாசங்கள் · Bible Aabaasam — Biblical Mirage';
  const total=S.reduce((a,s)=>a+s.items.length,0);
  main.innerHTML=`<section class="hero"><div class="muted notranslate" translate="no" style="color:var(--te)">பைபிள் ஆபாசங்கள் · Bible Aabaasam</div>
   <h1 class="tef">${T('பைபிள் ஆபாசங்கள்','Bible Aabaasam')}</h1>
   <p class="lead">${T(`${total} பகுதிகள் — பழைய தமிழ் பைபிள் (1914), KJV ஆங்கிலம், நவீன தமிழ் பைபிளுடன் ஒப்பீடு, பின்னணி மற்றும் தர்க்கரீதியான கேள்விகள்.`,`${total} passages — the old Tamil Bible (1914), the King James English, a comparison with the modern Tamil Bible, background and logical questions.`)}</p>
   ${tools('all')}</section>
   <div class="pgrid">${S.map((s,i)=>{const p=pdfs(s.id);return `<div class="card pcard" style="--c:${['#5a1414','#4a1a3d','#3d2a14','#5a1f3d','#2a1a4a','#1f2a4a'][i%6]}">
     <a class="top" href="boothulu_${s.id}.html"><span class="pn">${String(i+1).padStart(2,'0')}</span><h3 class="tef">${lang==='en'?esc(s.title_en):esc(s.title_te)}</h3><div class="ps">${lang==='both'?esc(s.title_en):''}</div></a>
     <div class="pbody"><div class="muted" style="font-size:.85em">${s.items.length} ${T('பகுதிகள்','passages')}</div>
     <div class="pact"><a class="btn" href="boothulu_${s.id}.html">${T('படியுங்கள்','Read')} →</a><a class="btn ghost" href="${p.te}" download>⬇ தமிழ்</a><a class="btn ghost" href="${p.en}" download>⬇ English</a><a class="btn ghost" href="${p.both}" download>⬇ இரண்டும்</a></div></div></div>`}).join('')}</div>
   ${(()=>{const L=S.flatMap(s=>s.items.filter(it=>it.missing_in_modern).map(it=>({s,it})));return L.length?`<section class="sec"><h2 class="tef">⚠ ${T('நவீன தமிழ் பைபிளில் நீக்கப்பட்ட / மாற்றப்பட்ட பகுதிகள்','Passages cut or changed in the modern Tamil Bible')} <span class="muted">· ${L.length}</span></h2><p class="sub">${T('1914 அச்சில் இருந்து, இன்றைய தமிழ் பைபிளில் (சஜீவ வாஹினி) இல்லாத சொற்கள் அல்லது வசனங்கள் உள்ள பகுதிகள்.','Passages where words or verses in the old Tamil Bible (1914) are missing from today\'s Tamil Bible (Sajeeva Vahini).')}</p><div class="card">${L.map(({s,it})=>`<div class="hit"><div class="w"><a href="boothulu_${s.id}.html#${it.id}"><b>${esc(it.label_te)}</b> · ${esc(it.label_en)}</a></div><div class="${lang==='en'?'':'tef'}">${esc(lang==='en'?it.modern_diff_en:it.modern_diff_te)}</div></div>`).join('')}</div></section>`:''})()}
   <footer class="foot">${T('தமிழ்: Tamil Bible 1914 (Bower version) — ஸ்கேன். ஆங்கிலம்: King James Version.','Tamil: the old Tamil Bible (1914) (British & Foreign Bible Society, Madras), scan on the Internet Archive. English: King James Version.')}</footer>`;
  wire();
}
function renderSection(){
  const i=S.findIndex(s=>s.id===ID), s=S[i]; if(!s){main.innerHTML='Not found';return}
  document.title=(lang==='en'?s.title_en:s.title_te)+' — பைபிள் ஆபாசங்கள்';
  const te=it=>!it.te_1881?`<div class="pv b81"><p class="muted">${(lang==='en'?OLDBIB.noold_en:OLDBIB.noold)||'The old edition does not cover this book; modern text shown.'}</p></div>${modernBlock(it)}`:`<div class="pv b81"><div class="pr"><b>${esc(it.label_te)}</b><span>${links(it)} · ${OLDBIB.year} · ${it.printed_pages&&it.printed_pages.length?T('பக்கம்','p.')+' '+it.printed_pages.join(', '):T('ஸ்கேன் பக்கம்','scan p.')+' '+it.pdf_pages.join(', ')} · <a href="${OLDBIB.view(it.pdf_pages[0])}" target="_blank" rel="noopener">${T('ஸ்கேன் பாருங்கள்','view scan')} ↗</a></span></div><p lang="${RL}" class="tef">${esc(it.te_1881)}</p>${it.notes_1881?`<div class="muted" style="font-size:.85em">${esc(it.notes_1881)}</div>`:''}${showImg?it.crops.map(c=>`<img class="bimg" src="img/boothulu/${c}.jpg" alt="1914 page: ${esc(it.label_en)}" loading="lazy">`).join(''):''}<div class="bpages">📄 ${T('மூல 1914 பக்கங்கள்','Old Tamil Bible PDF pages')}: ${[...new Set(it.pdf_pages)].map(n=>`<a href="${OLDBIB.pageimg(n)}" target="_blank" rel="noopener">${T('பக்கம்','page')} ${n}</a>`).join(' · ')}</div></div>${modernBlock(it)}`;
  const en=it=>`<div class="pv"><div class="pr"><b>${esc(it.label_en)} (KJV)</b><span>${links(it)}</span></div><p>${it.kjv.map(([n,t])=>`<sup>${n}</sup>${esc(t)}`).join(' ')}</p></div>`;
  main.style.setProperty('--c','#5a1414');
  main.innerHTML=`<section class="pcover" style="--c:#5a1414"><div class="series notranslate" translate="no">பைபிள் ஆபாசங்கள் · Bible Aabaasam · ${String(i+1).padStart(2,'0')}</div>
     <h1 class="tef">${lang==='en'?esc(s.title_en):esc(s.title_te)}</h1>${lang==='both'?`<div class="sub">${esc(s.title_en)}</div>`:''}
     <div class="sub tef" style="margin-top:8px">${lang==='en'?esc(s.intro_en):lang==='te'?esc(s.intro_te):esc(s.intro_te)+'<br>'+esc(s.intro_en)}</div></section>
   ${tools(s.id)}
   ${s.items.map((it,k)=>onlyMiss&&!it.missing_in_modern?'':`<article class="card ppt" id="${it.id}">
     <div class="ph"><span class="pnum">${k+1}</span><h2 class="tef">${lang==='en'?esc(it.head_en):lang==='te'?esc(it.head_te):esc(it.head_te)+'<span class="te" style="display:block;font-size:.8em;color:var(--muted)">'+esc(it.head_en)+'</span>'}</h2><button class="ibtn" data-copy="${it.id}" title="Copy link">🔗</button></div>
     ${(it.context_te||it.context_en)?`<div class="bctx"><b>📖 ${T('பின்னணி','Context')}</b>${lang==='both'?`<p lang="te" class="tef">${esc(it.context_te||'')}</p><p>${esc(it.context_en||'')}</p>`:`<p class="${lang==='te'?'tef':''}">${esc(lang==='te'?it.context_te:it.context_en)}</p>`}</div>`:''}
     ${lang==='te'?te(it):lang==='en'?en(it):`<div class="two"><div>${te(it)}</div><div>${en(it)}</div></div>`}
     <div class="pq"><b>❓ ${T('தர்க்கக் கேள்வி','Logical question')}</b>${lang==='both'?`<p lang="te" class="tef">${esc(it.q_te)}</p><p>${esc(it.q_en)}</p>`:`<p class="${lang==='te'?'tef':''}">${esc(lang==='te'?it.q_te:it.q_en)}</p>`}</div></article>`).join('')}
   <div class="pnav">${S[i-1]?`<a class="card" href="boothulu_${S[i-1].id}.html">← ${esc(lang==='en'?S[i-1].title_en:S[i-1].title_te)}</a>`:'<span></span>'}<a class="card" href="boothulu.html">☰ ${T('அனைத்துப் பிரிவுகள்','All sections')}</a>${S[i+1]?`<a class="card" href="boothulu_${S[i+1].id}.html">${esc(lang==='en'?S[i+1].title_en:S[i+1].title_te)} →</a>`:'<span></span>'}</div>`;
  wire();
}
function render(){ ID?renderSection():renderIndex(); tb.textContent=lang==='te'?'A English':'அ தமிழ்'; tb.classList.toggle('on',lang==='te'); finishPage();
  if(location.hash){const el=document.getElementById(location.hash.slice(1)); if(el) el.scrollIntoView();} }
render();
})();
