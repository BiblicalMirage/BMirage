/* Biblical Mirage — reader page for one text (data in window.GOSPEL) */
(function(){
const G=window.GOSPEL, M=G.meta||{};
const vid=n=>'v-'+String(n).replace(/[^\w]+/g,'-').replace(/^-|-$/g,'');
const ALL=[]; G.sections.forEach(s=>s.verses.forEach(v=>{v.sec=s;ALL.push(v)}));
const BOOKS=[...new Set(G.sections.map(s=>s.book).filter(Boolean))];
let HL=store.get('hl:'+G.slug,{});
let state={tab:'read',book:BOOKS[0]||null,q:''};
const gnCls=g=>/lean/i.test(g)?'b-lean':/not/i.test(g)?'b-ngn':'b-gn';

buildNav(G.slug);
document.title=G.title+' — Biblical Mirage';
const main=$('#main');
const nPar=ALL.filter(v=>v.par&&v.par.length).length;
main.innerHTML=`
<section class="ghead">
  <div class="te notranslate" translate="no">${esc(G.te_title||'')}</div>
  <h1>${esc(G.title)}</h1>
  <div class="facts">
    <span class="badge ${gnCls(M.gnostic||'')}">${esc(M.gnostic||'')}</span>
    ${M.date?`<span class="chip">📅 <b>${esc(M.date)}</b></span>`:''}
    ${M.type?`<span class="chip">📖 ${esc(M.type)}</span>`:''}
    ${M.language?`<span class="chip">🗣 ${esc(M.language)}</span>`:''}
    <span class="chip">🔢 <b>${ALL.length}</b> verses · <b>${G.sections.length}</b> sections</span>
    <span class="chip">🔗 <b>${nPar}</b> verses with Bible parallels</span>
  </div>
  <p class="sum">${esc(M.summary||'')}</p>
  <div class="muted" style="font-size:.85em">Text: ${esc(G.translation||'')}</div>
  <div class="links">${(()=>{const c=(window.CATALOG||[]).find(x=>x.slug===G.slug)||{},d=c.pdfs||{};return (d.te?`<a class="btn" href="${d.te}" download>⬇ தமிழ் PDF</a>`:'')+(d.en?`<a class="btn" href="${d.en}" download>⬇ English PDF</a>`:'')})()}${(G.online||[]).map(o=>`<a class="btn ghost" href="${esc(o.url)}" target="_blank" rel="noopener">${esc(o.label)} ↗</a>`).join('')}</div>
</section>
<div class="rtabs" role="tablist">
  <button data-t="read" class="on">📖 Read the text</button>
  <button data-t="parallels">🔗 Bible parallels</button>
  <button data-t="history">🏛 Story &amp; history</button>
  <button data-t="help">❓ How to use</button>
</div>
<div id="tab-read"></div><div id="tab-parallels" class="hidden"></div><div id="tab-history" class="hidden"></div><div id="tab-help" class="hidden"></div>`;

$$('.rtabs button').forEach(b=>b.onclick=()=>showTab(b.dataset.t));
function showTab(t){state.tab=t;$$('.rtabs button').forEach(b=>b.classList.toggle('on',b.dataset.t===t));
  ['read','parallels','history','help'].forEach(k=>$('#tab-'+k).classList.toggle('hidden',k!==t));
  if(t==='parallels'&&!$('#tab-parallels').innerHTML) renderParallels();
  if(t==='history'&&!$('#tab-history').innerHTML) renderHistory();
  if(t==='help'&&!$('#tab-help').innerHTML) renderHelp();
  finishPage();
}

/* ---------- READ ---------- */
const R=$('#tab-read');
R.innerHTML=`<div class="layout">
  <aside class="toc card notranslate-none" id="toc"></aside>
  <div>
    ${BOOKS.length>1?`<div class="books" id="books">${BOOKS.map(b=>`<button data-b="${esc(b)}">${esc(b)}</button>`).join('')}<button data-b="*">All books</button></div>`:''}
    <div class="rbar">
      <input class="search" id="q" type="search" placeholder="Search this text… (word, name, or verse number)" aria-label="Search this text">
      <button class="tog on" id="tPar" title="Show or hide Bible parallels">🔗 Parallels</button>
      <button class="tog" id="tFlow" title="Read as one continuous text">📃 Read as one text</button>
      <button class="tog" id="tHl" title="Show only my highlighted verses">★ My highlights</button>
    </div>
    <div id="secs"></div>
  </div></div>`;
if(BOOKS.length>1) $$('#books button').forEach(b=>b.onclick=()=>{state.book=b.dataset.b;renderRead()});
let qT; $('#q').oninput=e=>{clearTimeout(qT);qT=setTimeout(()=>{state.q=e.target.value.trim();renderRead()},200)};
$('#tPar').onclick=e=>{document.body.classList.toggle('nopar');e.target.classList.toggle('on',!document.body.classList.contains('nopar'))};
$('#tFlow').onclick=e=>{document.body.classList.toggle('flow');e.target.classList.toggle('on',document.body.classList.contains('flow'))};
$('#tHl').onclick=e=>{state.hlOnly=!state.hlOnly;e.target.classList.toggle('on',state.hlOnly);renderRead()};

function verseHTML(v,q){
  let t=esc(v.t);
  if(q){const re=new RegExp('('+q.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')+')','ig');t=t.replace(re,'<mark>$1</mark>')}
  const lost=/^\[[^\]]*\]$/.test(v.t.trim());
  const heads=(v.h||[]).map(h=>`<span class="mh">${esc(h)}</span>`).join('');
  return `<div class="v${HL[v.n]?' hl':''}" id="${vid(v.n)}" data-n="${esc(v.n)}">
    <div class="vn notranslate" translate="no" title="Highlight this verse">${esc(v.n)}</div>
    <div><div class="vt${lost?' lost':''}">${heads}${t}</div>
      ${v.note?`<div class="vnote">${esc(v.note)}</div>`:''}
      ${v.par&&v.par.length?`<div class="vpars">${v.par.map(parPill).join('')}</div>`:''}
    </div>
    <div class="vtools"><button data-a="link" title="Copy a link to this verse">🔗 Link</button><button data-a="cite" title="Copy the verse with its reference">⧉ Copy</button></div>
  </div>`;
}
function renderRead(){
  const q=state.q.toLowerCase();
  if(BOOKS.length>1) $$('#books button').forEach(b=>b.classList.toggle('on',b.dataset.b===(q?'*':state.book)));
  const secs=G.sections.filter(s=>q||state.hlOnly||!BOOKS.length||state.book==='*'||s.book===state.book);
  let html='',count=0;
  secs.forEach(s=>{
    const vs=s.verses.filter(v=>(!q||v.t.toLowerCase().includes(q)||String(v.n).toLowerCase()===q||(v.h||[]).join(' ').toLowerCase().includes(q))&&(!state.hlOnly||HL[v.n]));
    if((q||state.hlOnly)&&!vs.length) return;
    count+=vs.length;
    html+=`<section class="section card" id="s-${esc(s.id)}">
      <div class="shead"><span class="num notranslate" translate="no">${esc(s.num)}</span><h2>${esc(s.title||'Section '+s.num)}</h2>
        <div class="acts"><button class="ibtn" data-say="${esc(s.id)}" title="Read this section aloud">🔊</button></div></div>
      ${s.book&&BOOKS.length>1&&(q||state.book==='*')?`<div class="muted" style="font-size:.8em">${esc(s.book)}</div>`:''}
      ${s.intro?`<div class="story"><b>The story in simple words</b>${esc(s.intro)}</div>`:''}
      ${s.argument?`<p class="arg">Chapter summary (1820 edition): ${esc(s.argument)}</p>`:''}
      ${vs.map(v=>verseHTML(v,state.q)).join('')}
    </section>`;
  });
  if(!html) html=`<div class="card note-box">${state.hlOnly?'No highlighted verses yet — tap a verse number to highlight it.':'No verses match “'+esc(state.q)+'”.'}</div>`;
  else if(q) html=`<div class="muted" style="margin:0 0 10px">${count} verse${count===1?'':'s'} found for “${esc(state.q)}”.</div>`+html;
  $('#secs').innerHTML=html;
  renderToc(secs);
  finishPage();
}
function renderToc(secs){
  $('#toc').innerHTML=`<h4>Contents</h4>`+secs.map(s=>`<a href="#s-${esc(s.id)}"><span class="n notranslate" translate="no">${esc(s.num)}</span><span>${esc(s.title||'Section '+s.num)}</span></a>`).join('');
}
$('#secs').addEventListener('click',e=>{
  const v=e.target.closest('.v'); const say=e.target.closest('[data-say]');
  if(say){speak(say.dataset.say);return}
  if(!v) return;
  const n=v.dataset.n;
  if(e.target.classList.contains('vn')){ if(HL[n]) delete HL[n]; else HL[n]=1; store.set('hl:'+G.slug,HL); v.classList.toggle('hl',!!HL[n]); toast(HL[n]?'Highlighted '+n:'Highlight removed'); return}
  const a=e.target.dataset.a; if(!a) return;
  const url=location.href.split('#')[0]+'#'+vid(n);
  const txt=a==='link'?url:`“${ALL.find(x=>String(x.n)===n).t}” — ${G.title} ${n}\n${url}`;
  (navigator.clipboard?navigator.clipboard.writeText(txt):Promise.reject()).then(()=>toast(a==='link'?'Link copied':'Verse copied'),()=>{prompt('Copy this:',txt)});
  history.replaceState(null,'','#'+vid(n));
});
function speak(id){
  if(!('speechSynthesis' in window)){toast('Read-aloud is not supported in this browser');return}
  if(speechSynthesis.speaking){speechSynthesis.cancel();return}
  const el=$('#s-'+CSS.escape(id)); if(!el) return;
  const u=new SpeechSynthesisUtterance([...el.querySelectorAll('.shead h2,.story,.vt')].map(n=>n.textContent).join('. '));
  if(TE.on){u.lang=RLS[RL].sp;const tv=speechSynthesis.getVoices().find(x=>x.lang.toLowerCase().startsWith(RL));if(tv)u.voice=tv;else toast('No Tamil voice on this device')}
  u.rate=.95; speechSynthesis.speak(u); toast('Reading aloud — press 🔊 again to stop');
}
function gotoHash(){
  const h=decodeURIComponent(location.hash.slice(1)); if(!h) return;
  if(h.startsWith('v-')){
    const v=ALL.find(x=>vid(x.n)===h); if(!v) return;
    if(state.tab!=='read') showTab('read');
    if(BOOKS.length>1&&v.sec.book!==state.book&&state.book!=='*'){state.book=v.sec.book;renderRead()}
    const el=document.getElementById(h); if(el){el.scrollIntoView({block:'center'});el.classList.remove('flash');void el.offsetWidth;el.classList.add('flash')}
  } else if(h.startsWith('s-')){
    const s=G.sections.find(x=>'s-'+x.id===h); if(s&&BOOKS.length>1&&s.book!==state.book&&state.book!=='*'){state.book=s.book;renderRead()}
    const el=document.getElementById(h); if(el) el.scrollIntoView();
  } else if(['parallels','history','help'].includes(h)) showTab(h);
}
window.addEventListener('hashchange',gotoHash);

/* ---------- PARALLELS ---------- */
function renderParallels(){
  const by={}; ALL.forEach(v=>(v.par||[]).forEach(r=>{const b=(parseRef(r)||{book:r}).book;(by[b]=by[b]||[]).push([r,v])}));
  const order=['Matthew','Mark','Luke','John','Acts'];
  const books=Object.keys(by).sort((a,b)=>{const ia=order.indexOf(a),ib=order.indexOf(b);return (ia<0?99:ia)-(ib<0?99:ib)||by[b].length-by[a].length});
  const rows=ALL.filter(v=>v.par&&v.par.length);
  $('#tab-parallels').innerHTML=`<div style="margin-top:18px">
    <p class="muted">Every verse of <b>${esc(G.title)}</b> that echoes the Bible. <b>EN ↗</b> opens the King James Version on Bible Gateway; <b>தமிழ் ↗</b> opens the same verse in the Tamil Bible (BSI) on Sajeeva Vahini. Click a verse number to jump to it in the text.</p>
    <h3>Which Bible books does it echo?</h3>
    <div class="bookidx">${books.map(b=>`<div class="card"><b>${esc(b)} <span class="muted">· ${by[b].length}</span></b>${by[b].slice(0,40).map(([r,v])=>`<a href="#${vid(v.n)}" title="${esc(r)}">${esc(v.n)}</a>`).join(' ')}</div>`).join('')||'<div class="muted">No canonical parallels.</div>'}</div>
    <h3>All parallels, verse by verse</h3>
    <div class="card" style="overflow-x:auto"><table class="ptable"><thead><tr><th>Verse</th><th>${esc(G.title)}</th><th>Bible (English · தமிழ்)</th></tr></thead><tbody>
    ${rows.map(v=>`<tr><td><a class="notranslate" translate="no" href="#${vid(v.n)}">${esc(v.n)}</a></td><td class="q">${esc(v.t.length>260?v.t.slice(0,257)+'…':v.t)}</td><td>${v.par.map(parPill).join('')}</td></tr>`).join('')}
    </tbody></table></div></div>`;
}

/* ---------- HISTORY ---------- */
function renderHistory(){
  $('#tab-history').innerHTML=`<div class="prose" style="margin-top:18px">
    <dl class="kv card" style="padding:16px">
      ${M.date?`<dt>Written</dt><dd>${esc(M.date)}</dd>`:''}
      ${M.language?`<dt>Language</dt><dd>${esc(M.language)}</dd>`:''}
      ${M.manuscript?`<dt>Manuscripts</dt><dd>${esc(M.manuscript)}</dd>`:''}
      ${M.discovered?`<dt>Found / published</dt><dd>${esc(M.discovered)}</dd>`:''}
      ${M.type?`<dt>Kind of text</dt><dd>${esc(M.type)}</dd>`:''}
      ${M.gnostic?`<dt>Gnostic?</dt><dd>${esc(M.gnostic)}</dd>`:''}
      <dt>Text used here</dt><dd>${esc(G.translation||'')}</dd>
    </dl>
    <h2>The story of this text</h2>
    ${(M.history||[]).map(p=>`<p>${esc(p)}</p>`).join('')}
    ${M.jesus?`<h2>How Jesus is shown</h2><p>${esc(M.jesus)}</p>`:''}
    ${(M.themes||[]).length?`<h2>Main themes</h2><div class="themes">${M.themes.map(t=>`<span class="chip">${esc(t)}</span>`).join('')}</div>`:''}
    <h2>All sections at a glance</h2>
    ${G.sections.map(s=>`<p><a href="#s-${esc(s.id)}"><b>${esc(s.num)}. ${esc(s.title||'')}</b></a> — ${esc(s.intro||'')}</p>`).join('')}
  </div>`;
}
function renderHelp(){
  $('#tab-help').innerHTML=`<div class="prose card" style="margin-top:18px;padding:18px 22px">
    <ul>
      <li><b>Every verse has its own address.</b> Hover a verse (or look under it on a phone) and press <b>🔗 Link</b> to copy a link straight to it. <b>⧉ Copy</b> copies the verse with its reference.</li>
      <li><b>Tap a verse number</b> to highlight it (saved on this device). Use <b>★ My highlights</b> to see only those.</li>
      <li>The green pills are <b>Bible parallels</b>: <b>EN ↗</b> = English (KJV, Bible Gateway), <b>தமிழ் ↗</b> = Tamil Bible (BSI, Sajeeva Vahini).</li>
      <li><b>The story in simple words</b> boxes retell each section plainly. 🔊 reads a section aloud.</li>
      <li><b>அ தமிழ்</b> (top bar) translates the whole page into Tamil with Google Translate (needs internet). Dates switch to <b>பொ.ச.</b> (பொது சகாப்தம், CE) and <b>பொ.ச.மு.</b> (பொது சகாப்தத்திற்கு முன், BCE). Machine translation is approximate.</li>
      <li><b>📃 Read as one text</b> removes the boxes so the text reads like a book. The search box finds any word or verse number.</li>
      <li>Wording: ${esc(G.translation||'')}. Ancient gaps in the manuscripts are shown in [square brackets].</li>
    </ul></div>`;
}

renderRead();
finishPage();
if(location.hash) setTimeout(gotoHash,60);
})();
