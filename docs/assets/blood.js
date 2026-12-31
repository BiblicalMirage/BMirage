/* Biblical Mirage — Blood & Desire: sex and violence in the Bible, as an animated page.
   Content: window.BLOOD from data/blood.js = {page, S: regional strings, E: English strings,
   V: regional Bible text per verse id, K: KJV per verse id, U: ui string ids}. */
(function(){
const B=window.BLOOD, S=B.S||{}, E=B.E||{}, U=B.U||{};
buildNav('blood');
const reduce=matchMedia('(prefers-reduced-motion:reduce)').matches;

/* text in the regional language, with the English under it */
function t(id,tag){ if(!id) return ''; const r=S[id], e=E[id]; tag=tag||'span';
  if(!r||r===e) return `<${tag} class="en1">${esc(e)}</${tag}>`;
  return `<${tag} class="tef notranslate" translate="no">${esc(r)}</${tag}><span class="x-en">${esc(e)}</span>`; }
const u=k=>t(U[k]);
const uo=k=>esc(S[U[k]]||E[U[k]]||'');           // one-language label, for buttons
function ref(r){ if(!r) return ''; const x=bibleUrls(r);
  if(!x) return `<span class="x-ref notranslate" translate="no">${esc(r)}</span>`;
  return `<span class="x-ref notranslate" translate="no"><a href="${x.en}" target="_blank" rel="noopener" title="${esc(r)} · KJV · Bible Gateway">${esc(r)} ↗</a><a class="x-rl" href="${x.te}" target="_blank" rel="noopener" title="${esc(r)} · ${RLS[RL].e}">${RLS[RL].n} ↗</a></span>`; }
const fmt=n=>Number(n).toLocaleString('en-US');
const head=x=>`<div class="x-kick">${t(x.kicker)}</div><h2>${t(x.title)}</h2>${x.lede?`<p class="x-lede">${t(x.lede)}</p>`:''}`;
const foot=x=>x.foot?`<p class="x-foot">${t(x.foot)}</p>`:'';

function verse(x){
  const bib=(B.V||{})[x.v], kjv=(B.K||{})[x.v];
  return `<div class="x-verse x-card">
    ${bib?`<div class="x-bib tef notranslate" translate="no">“${esc(bib)}”</div>`:''}
    <div class="x-kjv">“${esc(kjv)}”</div>
    <div class="x-plain"><b>${uo('plain')}</b>${t(x.plain)}</div>
    ${x.note?`<div class="x-vnote">${t(x.note)}</div>`:''}
    <div style="margin-top:8px">${ref(x.ref)}</div></div>`; }

let sid=0;
const R={
 hero:x=>`<section class="x-hero" id="top"><div class="x-rain" aria-hidden="true">${Array.from({length:22},(_,i)=>`<i style="left:${(i*4.6+Math.random()*3).toFixed(1)}%;animation-duration:${(3+Math.random()*4).toFixed(1)}s;animation-delay:-${(Math.random()*6).toFixed(1)}s;transform:scale(${(.5+Math.random()*.7).toFixed(2)})"></i>`).join('')}</div>
   <div style="position:relative"><div class="x-kick">${t(x.kicker)}</div>
   <h1><span class="x-heart" aria-hidden="true">🩸</span> ${t(x.title)}</h1>
   <p class="x-lede">${t(x.lede)}</p><p class="x-note">⚠️ ${t(x.note)}</p>
   <div class="x-acts">${x.acts.map(a=>`<a href="${a.href}"><small>${uo('act')} ${a.n}</small><b>${a.emoji} ${t(a.title)}</b><span>${t(a.text)}</span></a>`).join('')}</div></div></section>`,
 verse:x=>`<section class="x-sec x-rv">${verse(x)}</section>`,
 act:x=>`<section class="x-sec x-act x-rv" id="${x.id}"><div class="x-rn">${x.n}</div><div class="x-ico">${x.emoji}</div><h2>${t(x.title)}</h2><p class="x-lede">${t(x.lede)}</p></section>`,
 tally:x=>`<section class="x-sec x-rv">${head(x)}<div class="x-tally">
   <div class="x-card x-god"><div class="x-lab">🔥 ${t(x.god_label)}</div><div class="x-num x-cnt" data-n="${x.god}">${fmt(x.god)}</div><p>${t(x.god_note)}</p></div>
   <div class="x-card x-sat"><div class="x-lab">😈 ${t(x.satan_label)}</div><div class="x-num x-cnt" data-n="${x.satan}">${fmt(x.satan)}</div><p>${t(x.satan_note)}</p>${ref(x.satan_ref)}</div></div>
   <div class="x-tbar"><span>${t(x.god_label)}</span><div class="x-t"></div><span>${t(x.satan_label)}</span><div class="x-s"></div></div>
   <p class="x-foot">${t(x.ratio)}</p></section>`,
 bars:x=>{const m=Math.max(...x.items.map(i=>i.n));return `<section class="x-sec x-rv">${head(x)}<div class="x-bars">${x.items.map((i,k)=>`<div class="x-bar"><div class="x-l">${t(i.label)} ${ref(i.ref)}</div><div class="x-track"><div class="x-fill" style="--w:${(i.n/m*100).toFixed(2)}%;--d:${k*.08}s"></div></div><div class="x-num x-cnt" data-n="${i.n}" style="min-width:${fmt(i.n).length}ch">${fmt(i.n)}</div></div>`).join('')}</div>${foot(x)}</section>`},
 cols:x=>{const m=Math.max(...x.items.map(i=>i.n));return `<section class="x-sec x-rv">${head(x)}<div class="x-cols">${x.items.map((i,k)=>`<div class="x-col ${i.nt?'x-nt':''}"><b class="x-num">${i.n}</b><div class="x-c" style="--h:${(i.n/m*100).toFixed(1)}%;--d:${k*.1}s"></div></div>`).join('')}</div><div class="x-collab">${x.items.map(i=>`<div>${t(i.label)}</div>`).join('')}</div>${foot(x)}</section>`},
 cards:x=>`<section class="x-sec x-rv" ${x.id?`id="${x.id}"`:''}>${head(x)}<div class="x-cards">${x.items.map((i,k)=>`<div class="x-card" style="--i:${k}"><div class="x-em" aria-hidden="true">${i.emoji}</div>${ref(i.ref)}<h3>${t(i.head)}</h3><p>${t(i.text)}</p></div>`).join('')}</div>${foot(x)}</section>`,
 story:x=>{const id='st'+(sid++);return `<section class="x-sec x-rv x-story x-${x.accent}" id="story-${x.id}" data-story="${id}">
   <div class="x-kick">📖 ${u('story')} · ${ref(x.ref)}</div><h2>${t(x.title)}</h2>
   <div class="x-beats">${x.beats.map((b,k)=>`<div class="x-beat${k===0?' x-on x-cur':''}"><div class="x-bn">${k+1}<span aria-hidden="true">${b.emoji}</span></div><h3>${t(b.head)}</h3><p>${t(b.text)}</p>${ref(b.ref)}</div>`).join('')}</div>
   <div class="x-sctl"><button type="button" class="x-snext">${uo('next')} →</button><span class="x-dots">${x.beats.map((b,k)=>`<i class="${k===0?'x-on':''}"></i>`).join('')}</span><span class="x-hint">${u('tap')}</span></div></section>`},
 group:x=>`<section class="x-sec x-rv" ${x.id?`id="${x.id}"`:''}>${head(x)}${x.items.map(verse).join('')}${x.stats?stats(x.stats):''}</section>`,
 river:x=>`<section class="x-sec x-rv">${head(x)}${x.items.map(verse).join('')}
   <div class="x-river" aria-hidden="true"><svg viewBox="0 0 1200 120" preserveAspectRatio="none"><defs><linearGradient id="bdr" x1="0" x2="1"><stop offset="0" stop-color="var(--bd-rose)"/><stop offset=".5" stop-color="var(--bd-red)"/><stop offset="1" stop-color="var(--bd-rose)"/></linearGradient></defs>
   <path fill="url(#bdr)" opacity=".85" d="M0 50 Q75 20 150 50 T300 50 T450 50 T600 50 T750 50 T900 50 T1050 50 T1200 50 V120 H0Z"/><path fill="var(--bd-red)" opacity=".5" d="M0 70 Q75 45 150 70 T300 70 T450 70 T600 70 T750 70 T900 70 T1050 70 T1200 70 V120 H0Z"/></svg></div>
   ${stats(x.stats)}</section>`,
 words:x=>`<section class="x-sec x-rv">${head(x)}<div class="x-words">${x.items.map(i=>`<div class="x-card"><div class="x-heb" lang="he">${i.heb}</div><div class="x-tr">${i.tr}</div><p>${t(i.text)}</p>${ref(i.ref)}</div>`).join('')}</div>${foot(x)}</section>`,
 timeline:x=>`<section class="x-sec x-rv">${head(x)}<div class="x-tl">${x.items.map((i,k)=>`<div class="x-ev x-${i.kind}" style="--i:${k}"><div class="x-date notranslate" translate="no">${i.date} BCE</div><h3>${i.emoji} ${t(i.head)}</h3><p>${t(i.text)}</p>${ref(i.ref)}</div>`).join('')}</div>${foot(x)}</section>`,
 compare:x=>{const side=(s,c)=>`<div class="x-card x-side ${c}"><h3>${s.emoji} ${t(s.head)}</h3><ul>${s.items.map(i=>`<li>${t(i.text,'div')} ${ref(i.ref)}</li>`).join('')}</ul></div>`;
   return `<section class="x-sec x-rv">${head(x)}<div class="x-cmp">${side(x.left,'l')}${side(x.right,'r')}</div></section>`},
 flow:x=>`<section class="x-sec x-rv" ${x.id?`id="${x.id}"`:''}>${head(x)}<div class="x-flow">${x.items.map((i,k)=>`${k?'<span class="x-ar" aria-hidden="true">→</span>':''}<div class="x-st" style="--i:${k}"><div class="x-big">${t(i.big)}</div><p>${t(i.text)}</p>${ref(i.ref)}</div>`).join('')}</div>
   <div class="x-pieces" aria-hidden="true">${Array.from({length:12},(_,k)=>`<i style="--x:${(Math.random()*160-80).toFixed(0)}px;--y:${(Math.random()*-90-20).toFixed(0)}px;--d:${(k*.07).toFixed(2)}s"></i>`).join('')}</div><p class="x-pcap notranslate" translate="no">12 → 12</p></section>`,
 table:x=>`<section class="x-sec x-rv">${head(x)}<table class="x-ltab"><thead><tr>${x.head.map(h=>`<th>${t(h)}</th>`).join('')}</tr></thead><tbody>${x.rows.map(r=>`<tr class="x-${r.kind}"><td>${t(r.a)}</td><td>${ref(r.ref)}</td><td>${t(r.c)}</td></tr>`).join('')}</tbody></table>${foot(x)}</section>`,
 steps:x=>`<section class="x-sec x-rv" ${x.id?`id="${x.id}"`:''}>${head(x)}<div class="x-steps"><ol>${x.items.map(i=>`<li><div>${t(i.text,'div')} ${ref(i.ref)}</div></li>`).join('')}</ol>${verse(x.verse)}</div></section>`,
 lenses:x=>`<section class="x-sec x-rv">${head(x)}<div class="x-lenses">${x.items.map((i,k)=>`<div class="x-card" style="--i:${k}"><div class="x-em" aria-hidden="true">${i.emoji}</div><div class="x-who">${t(i.who)}</div><h3>${t(i.head)}</h3><p>${t(i.text)}</p></div>`).join('')}</div></section>`,
 questions:x=>`<section class="x-sec x-rv"><h2>${t(x.title)}</h2><ol class="x-qs">${x.items.map(i=>`<li><div>${t(i,'div')}</div></li>`).join('')}</ol></section>`,
 sources:x=>`<section class="x-sec x-rv"><h2>📚 ${t(x.title)}</h2><div class="x-srcs">${x.items.map(i=>`<div class="x-card"><b class="notranslate" translate="no">${esc(i.head)}</b>${t(i.text)}</div>`).join('')}</div>
   <a class="btn x-totop" href="#top">↑ ${uo('top')}</a> <a class="btn ghost x-totop" href="index.html">🏠 ${uo('home')}</a></section>`,
};
function stats(a){return `<div class="x-stats">${a.map((s,k)=>`<div class="x-card" style="--i:${k}"><div class="x-em" aria-hidden="true">${s.emoji}</div><div class="x-num ${s.t?'':'x-cnt'}" ${s.t?'':`data-n="${s.n}"`}>${s.t?esc(s.t):fmt(s.n)}</div><p>${t(s.text)}</p>${ref(s.ref)}</div>`).join('')}</div>`}

const showEn=store.get('bd_en',true);
$('#main').innerHTML=`<div class="bd ${showEn?'':'x-noen'}" id="bd">
  <div class="x-entog"><button type="button" id="enBtn" aria-pressed="${showEn}">English ${showEn?'✓':''}</button></div>
  ${B.page.map(x=>(R[x.type]||(()=>''))(x)).join('')}</div>`;
$('#enBtn').onclick=()=>{const on=!$('#bd').classList.toggle('x-noen');store.set('bd_en',on);$('#enBtn').setAttribute('aria-pressed',on);$('#enBtn').textContent='English '+(on?'✓':'')};

/* stories: one beat per tap */
$$('.x-story').forEach(st=>{
  const beats=[...st.querySelectorAll('.x-beat')], dots=[...st.querySelectorAll('.x-dots i')], btn=st.querySelector('.x-snext');
  let k=0;
  const paint=()=>{beats.forEach((b,i)=>{b.classList.toggle('x-on',i<=k);b.classList.toggle('x-cur',i===k)});dots.forEach((d,i)=>d.classList.toggle('x-on',i<=k));
    btn.textContent=k<beats.length-1?`${uo('next')} →`:`↺ ${uo('replay')}`};
  btn.onclick=()=>{k=k<beats.length-1?k+1:0;paint()};
  beats.forEach((b,i)=>b.addEventListener('click',()=>{k=i;paint()}));
  if(reduce){k=beats.length-1;paint()}
});

/* counters */
function count(el){const n=+el.dataset.n; if(reduce||!n){el.textContent=fmt(n);return}
  const t0=performance.now(),dur=1400;const f=now=>{const p=Math.min(1,(now-t0)/dur),e=1-Math.pow(1-p,3);el.textContent=fmt(Math.round(n*e));if(p<1)requestAnimationFrame(f)};requestAnimationFrame(f)}

/* reveal on scroll */
const io=new IntersectionObserver(es=>es.forEach(e=>{if(!e.isIntersecting)return;const s=e.target;s.classList.add('x-in');s.querySelectorAll('.x-cnt').forEach(count);io.unobserve(s)}),{threshold:.15});
$$('.bd .x-rv').forEach(s=>{if(reduce)s.classList.add('x-in');else io.observe(s)});
if(location.hash){const el=document.getElementById(location.hash.slice(1));if(el){el.classList.add('x-in');setTimeout(()=>el.scrollIntoView(),50)}}
})();
