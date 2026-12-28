/* Direct Contradictions · the same content as the app's "Direct Contradictions" screen.
   data/contra.js  -> window.CONTRA (verse-vs-verse items, topics; verses in data/cv/<topic>.js, loaded on demand)
   data/direct.js  -> window.DIRECT {ui, uien, groups, law[], lawText{}, ids[], detail{id:{en,r}}, pam[]}
   routes: #law · #verse · #law/<group> · #verse/<topic> · #i=<id> · #q=<words>                         */
(function(){
const D=window.DIRECT, C=window.CONTRA||{topics:[],items:[]};
const TP={}; C.topics.forEach(t=>TP[t.id]=t);
const VI={}; C.items.forEach(i=>VI[i.id]=i);
const VERSE=D.ids.map(id=>VI[id]).filter(Boolean), LAW=D.law, GR={}; D.groups.forEach(g=>GR[g.id]=g);
const LIDS=new Set(LAW.map(c=>c.id));
window.CV=window.CV||{};
let lang=store.get('blang','te');
buildNav('contra',{native:true});
$('#teBtn').onclick=()=>setLang(lang==='te'?'en':'te');
const main=$('#main');
const U=k=>lang==='en'?D.uien[k]:lang==='te'?D.ui[k]:`${D.ui[k]} · ${D.uien[k]}`;
const T=(r,en)=>lang==='en'?(en||r):lang==='te'?(r||en):(r&&en&&r!==en?`${r} · ${en}`:(r||en));
const TB=(r,en,tag='p')=>lang==='both'&&r&&en&&r!==en?`<${tag} lang="${RL}" class="tef">${r}</${tag}><${tag} lang="en" class="en2">${en}</${tag}>`:lang==='en'?`<${tag} lang="en">${en||r}</${tag}>`:`<${tag} lang="${RL}" class="tef">${r||en}</${tag}>`;
function setLang(l){lang=l;store.set('blang',l);route()}
const css=document.createElement('style');css.textContent=`
.dmodes{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:14px 0 6px}
.dmodes a{display:block;text-align:center;padding:12px;border-radius:14px;border:1px solid var(--line);background:var(--panel);text-decoration:none;color:inherit;font-weight:600}
.dmodes a.on{border:2px solid var(--c);background:color-mix(in srgb,var(--c) 14%,var(--panel))}
.dmodes small{display:block;font-weight:400;color:var(--muted);font-size:.8em;margin-top:2px}
.ddet{margin-top:12px;padding:12px 14px;border-radius:12px;background:color-mix(in srgb,var(--c) 8%,var(--panel));border:1px solid color-mix(in srgb,var(--c) 35%,var(--line))}
.ddet b,.dsh b{display:block;margin-bottom:4px}
.dsh{margin:0 0 10px;color:var(--muted)}
.dverdict{margin:10px 0 0;font-weight:700;color:#b45309}
.vbox .vcp{border:0;background:none;cursor:pointer;font-size:.85em;color:var(--accent);padding:0 4px}
.dpam{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin-top:10px}
.dpam .pt{flex-basis:100%;font-weight:600}
.dtop{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin-top:10px}
.dlaw .cslab{width:30px;height:30px}
`;document.head.append(css);

/* ---------- references & verses ---------- */
const TEB=window.TE_BOOKS||[];
function rRef(r){const p=parseRef(r);if(!p)return r;const i=(window.EN_BOOKS||[]).indexOf(p.book);return i<0?r:r.replace(p.book,TEB[i])}
const refLab=r=>lang==='en'?r:lang==='te'?rRef(r):`${rRef(r)} · ${r}`;
function loadTopics(ids,cb){
  const need=[...new Set(ids)].filter(t=>TP[t]&&!TP[t]._ld); if(!need.length) return cb();
  let n=need.length; need.forEach(id=>{const s=document.createElement('script');s.src=`data/cv/${id}.js?v=${C.v||''}`;s.onload=s.onerror=()=>{TP[id]._ld=1;if(!--n)cb()};document.head.append(s)});
}
const clean=(r,t)=>{t=String(t||'').trim(); if(!/[-,]/.test(r)) t=t.replace(/^\d+\s+/,''); return t};
function vtext(r){ // {r: regional text, en: KJV}
  const L=D.lawText[r]; if(L) return {r:clean(r,L.r),en:clean(r,L.en)};
  const v=CV[r]||{}; return {r:clean(r,v.te||v.m||''),en:clean(r,v.en||'')};
}
function verse(r){
  const v=vtext(r), u=bibleUrls(r)||{};
  const txt=lang==='en'?`<p class="ven">“${esc(v.en)}”</p>`:lang==='te'?`<p lang="${RL}" class="vte tef">“${esc(v.r||v.en)}”</p>`:`${v.r?`<p lang="${RL}" class="vte tef">“${esc(v.r)}”</p>`:''}<p class="ven">“${esc(v.en)}”</p>`;
  return `<div class="vbox"><div class="vr"><b class="notranslate" translate="no">${esc(refLab(r))}</b><span class="vl">
    <a href="${u.en}" target="_blank" rel="noopener">Bible Gateway ↗</a><a class="tel" href="${u.te}" target="_blank" rel="noopener">${RL==='te'?'సజీవ వాహిని':RLS[RL].n} ↗</a>
    <button class="vcp" data-cv="${esc(r)}" title="${esc(U('copyVerse'))}">📋</button></span></div>${(v.r||v.en)?txt:''}</div>`;
}
const vplain=r=>{const v=vtext(r);const t=lang==='en'?v.en:(v.r||v.en);return `${refLab(r)}\n“${t}”`};

/* ---------- one card ---------- */
function model(id){
  if(LIDS.has(id)){const c=LAW.find(x=>x.id===id);const g=GR[c.g];return {id,law:true,color:g.color,tag:`${g.icon} ${T(g.r,g.en)}`,title:[c.t,c.t_en],
    sides:[{lab:'📜',head:U('ruleSays'),txt:[c.rule,c.rule_en],refs:c.ruleRefs},{lab:'⚠',head:U('butDid'),txt:[c.did,c.did_en],refs:c.didRefs}],verdict:U('lawBroken')}}
  const it=VI[id], t=TP[it.t]||{};
  return {id,law:false,topic:it.t,color:t.color||'var(--accent)',tag:`${t.icon||''} ${T(t.title_te,t.title_en)}`,title:[it.title_te,it.title_en],
    sides:it.sides.map((s,i)=>({lab:'AB'[i],head:U(i?'sideB':'sideA'),txt:[s.te,s.en],refs:s.refs})),verdict:U('bothCant'),
    ex:[it.ex_te,it.ex_en],q:[it.q_te,it.q_en],tr:[it.tr_te,it.tr_en]}
}
function card(id,n){
  const m=model(id), d=D.detail[id];
  const side=s=>`<div class="cside"><div class="cslab">${s.lab}</div><div class="csbody"><div class="muted small">${esc(s.head)}</div>${TB(esc(s.txt[0]),esc(s.txt[1]),'h4')}${s.refs.map(verse).join('')}</div></div>`;
  return `<article class="ccard card ${m.law?'dlaw':''}" id="${id}" style="--c:${m.color}">
   <div class="chead"><span class="cnum">${n}</span><span class="muted small">${esc(m.tag)}</span></div>
   <h3>${TB(esc(m.title[0]),esc(m.title[1]),'span')}</h3>
   ${m.ex&&(m.ex[0]||m.ex[1])?`<div class="dsh"><b>💡 ${esc(U('short'))}</b>${TB(esc(m.ex[0]),esc(m.ex[1]))}</div>`:''}
   <div class="csides two">${side(m.sides[0])}<div class="cvs">${m.law?'⬇':'VS'}</div>${side(m.sides[1])}</div>
   <div class="dverdict">⚡ ${esc(m.verdict)}</div>
   ${d?`<div class="ddet"><b>📖 ${esc(U('detail'))}</b>${TB(esc(d.r),esc(d.en))}</div>`:''}
   ${m.tr&&(m.tr[0]||m.tr[1])?`<div class="ctr"><b>🔁 ${esc(U('tr'))}</b>${TB(esc(m.tr[0]),esc(m.tr[1]))}</div>`:''}
   ${m.q&&(m.q[0]||m.q[1])?`<div class="cq"><b>❓ ${esc(U('q'))}</b>${TB(esc(m.q[0]),esc(m.q[1]))}</div>`:''}
   <div class="cact"><button class="btn ghost sm" data-cp="${id}">📋 ${esc(U('copy'))}</button>
     <button class="btn ghost sm" data-sh="${id}">📤 ${esc(U('share'))}</button>
     <button class="btn ghost sm" data-ln="${id}">🔗 ${esc(U('link'))}</button>
     <a class="btn ghost sm" data-wa="${id}" href="#" target="_blank" rel="noopener">🟢 WhatsApp</a></div>
  </article>`;
}
const pick=(a)=>lang==='en'?(a[1]||a[0]):(a[0]||a[1]);
const url=id=>location.href.split('#')[0]+'#i='+id;
function plain(id){ // full text of one card, for copy / share
  const m=model(id), d=D.detail[id], L=[];
  L.push(pick(m.title)); L.push('');
  m.sides.forEach(s=>{L.push(`${s.lab} ${s.head}: ${pick(s.txt)}`); s.refs.forEach(r=>L.push(vplain(r))); L.push('')});
  L.push('⚡ '+m.verdict);
  if(d) L.push('', lang==='en'?d.en:d.r);
  if(m.q&&pick(m.q)) L.push('', '❓ '+pick(m.q));
  L.push('', url(id));
  return L.join('\n');
}
function copyText(t,msg){(navigator.clipboard?navigator.clipboard.writeText(t):Promise.reject()).then(()=>toast(msg||U('copied')),()=>prompt('Copy:',t))}

/* ---------- pages ---------- */
const PAGE=20; let shown=PAGE;
function pamBox(){
  if(!D.pam.length) return '';
  const pdf=(id,l)=>RL==='te'?`pamphlets/${id}_${l}.pdf`:(l==='en'?`../pamphlets/${id}_en.pdf`:`pamphlets/${id}_${RL}.pdf`);
  return `<div class="dpam"><span class="pt">🖨 ${esc(U('pdf'))}</span>${D.pam.map(p=>`<span class="dtop"><b>${esc(T(p.title_r,p.title_en))}</b>
    <a class="btn sm" href="${pdf(p.id,RL)}" download>⬇ ${RLS[RL].n} PDF</a><a class="btn sm ghost" href="${pdf(p.id,'en')}" download>⬇ English PDF</a>
    <a class="btn sm ghost" href="pamphlet_${p.id}.html">${esc(U('read'))}</a></span>`).join('')}</div>`;
}
const langSw=()=>`<div class="lsw notranslate" translate="no" role="group" aria-label="Language"><button data-l="te" class="${lang==='te'?'on':''}">${RLS[RL].n}</button><button data-l="en" class="${lang==='en'?'on':''}">English</button><button data-l="both" class="${lang==='both'?'on':''}">${RLS[RL].n} + English</button></div>`;
const norm=s=>String(s||'').toLowerCase().replace(/[.,;:!?()"'’“”·—–-]/g,' ').replace(/\s+/g,' ').trim();
function hay(id){const m=model(id),d=D.detail[id]||{};return norm([...m.title,...m.sides.flatMap(s=>[...s.txt,...s.refs,...s.refs.map(rRef)]),...(m.ex||[]),...(m.q||[]),d.r,d.en,m.tag].join(' '))}
const HAY={};
function search(q){const w=norm(q).split(' ').filter(Boolean);if(!w.length)return[];return [...LAW.map(c=>c.id),...VERSE.map(i=>i.id)].filter(id=>{HAY[id]=HAY[id]||hay(id);return w.every(x=>HAY[id].includes(x))})}

function render(mode,sub,q,focus){
  const law=mode==='law';
  const groups=law?D.groups.map(g=>({id:g.id,lab:`${g.icon} ${T(g.r,g.en)}`,n:LAW.filter(c=>c.g===g.id).length,color:g.color}))
    :C.topics.map(t=>({id:t.id,lab:`${t.icon} ${T(t.title_te,t.title_en)}`,n:VERSE.filter(i=>i.t===t.id).length,color:t.color})).filter(t=>t.n);
  let ids=q?search(q):law?LAW.filter(c=>!sub||c.g===sub).map(c=>c.id):VERSE.filter(i=>!sub||i.t===sub).map(i=>i.id);
  if(focus&&!ids.includes(focus)) ids=[focus,...ids];
  if(focus) shown=Math.max(shown,ids.indexOf(focus)+1);
  const list=ids.slice(0,shown);
  document.title=`${D.ui.simpleContra} · Direct Bible Contradictions — Biblical Mirage`;
  main.innerHTML=`<section class="hero chero"><div class="muted notranslate" translate="no">${esc(D.ui.simpleContra)} · ${esc(D.uien.simpleContra)}</div>
    <h1 class="tef">⚔ ${esc(U('simpleContra'))}</h1><p class="lead">${esc(lang==='en'?D.uien.lead:D.ui.lead)}</p>
    <div class="dmodes"><a href="#law" class="${law&&!q?'on':''}" style="--c:#b91c1c">📜 ${esc(U('lawVsLife'))} · ${LAW.length}<small>${esc(lang==='en'?D.uien.lawLead:D.ui.lawLead)}</small></a>
      <a href="#verse" class="${!law&&!q?'on':''}" style="--c:#1d4ed8">⚔ ${esc(U('verseVsVerse'))} · ${VERSE.length}<small>${esc(lang==='en'?D.uien.verseLead:D.ui.verseLead)}</small></a></div>
    <div class="csearch"><input class="search" id="dq" type="search" value="${esc(q||'')}" placeholder="${esc(U('search'))}" aria-label="Search"></div>
    ${q?'':`<div class="kchips"><button data-g="" class="${!sub?'on':''}">${esc(U('all'))} <small>${law?LAW.length:VERSE.length}</small></button>${groups.map(g=>`<button data-g="${g.id}" class="${sub===g.id?'on':''}">${esc(g.lab)} <small>${g.n}</small></button>`).join('')}</div>`}
    <div class="ptools">${langSw()}<button class="btn ghost sm" id="rnd">🎲 ${esc(U('random'))}</button></div>
    ${pamBox()}</section>
    ${q?`<h2 class="sech">🔎 ${ids.length} ${esc(U('results'))}</h2>${ids.length?'':`<p class="muted">${esc(U('none'))}</p>`}`:''}
    <div id="dlist"><p class="muted">⏳</p></div>
    ${ids.length>shown?`<p style="text-align:center"><button class="btn" id="dmore">${esc(U('more'))} (${shown} / ${ids.length})</button></p>`:''}`;
  const topics=list.filter(id=>!LIDS.has(id)).map(id=>VI[id].t);
  loadTopics(topics,()=>{
    $('#dlist').innerHTML=list.map((id,i)=>card(id,i+1)).join('');
    wire(mode,sub,q);
    if(focus){const e=document.getElementById(focus); if(e){e.scrollIntoView({block:'start'}); e.classList.add('flash')}}
  });
  wireTop(mode,sub,q,ids);
}
function wireTop(mode,sub,q,ids){
  main.querySelectorAll('[data-l]').forEach(b=>b.onclick=()=>setLang(b.dataset.l));
  main.querySelectorAll('[data-g]').forEach(b=>b.onclick=()=>{shown=PAGE;location.hash=mode+(b.dataset.g?'/'+b.dataset.g:'')});
  const inp=$('#dq'); if(inp){micify(inp); let t; inp.oninput=()=>{clearTimeout(t);t=setTimeout(()=>{shown=PAGE;const v=inp.value.trim();history.replaceState(null,'',v?'#q='+encodeURIComponent(v):'#'+mode);route();const n=$('#dq');n.focus();n.setSelectionRange(n.value.length,n.value.length)},350)}}
  const rnd=$('#rnd'); if(rnd) rnd.onclick=()=>{const all=mode==='law'?LAW.map(c=>c.id):VERSE.map(i=>i.id);location.hash='i='+all[Math.floor(Math.random()*all.length)]};
  const more=$('#dmore'); if(more) more.onclick=()=>{shown+=PAGE;render(mode,sub,q)};
}
function wire(){
  main.querySelectorAll('[data-cv]').forEach(b=>b.onclick=()=>copyText(vplain(b.dataset.cv)+'\n'+location.href.split('#')[0]));
  main.querySelectorAll('[data-cp]').forEach(b=>b.onclick=()=>copyText(plain(b.dataset.cp)));
  main.querySelectorAll('[data-ln]').forEach(b=>b.onclick=()=>copyText(url(b.dataset.ln),U('copied')));
  main.querySelectorAll('[data-sh]').forEach(b=>b.onclick=()=>{const id=b.dataset.sh,t=plain(id);
    if(navigator.share) navigator.share({title:pick(model(id).title),text:t}).catch(()=>{}); else copyText(t)});
  main.querySelectorAll('[data-wa]').forEach(a=>a.href='https://wa.me/?text='+encodeURIComponent(plain(a.dataset.wa)));
  finishPage();
}
function route(){
  const h=decodeURIComponent(location.hash.slice(1));
  if(h.startsWith('q=')) return render('verse','',h.slice(2));
  if(h.startsWith('i=')){const id=h.slice(2); if(LIDS.has(id)) return render('law',LAW.find(c=>c.id===id).g,'',id); if(VI[id]) return render('verse',VI[id].t,'',id)}
  const [mode,sub]=h.split('/'); render(mode==='verse'?'verse':'law',sub||'','');
}
addEventListener('hashchange',()=>{if(!/^#q=/.test(location.hash))shown=PAGE;route()}); route();
})();
