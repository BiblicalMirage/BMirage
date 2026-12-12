/* Biblical Mirage — dashboard */
(function(){
const C=window.CATALOG, CANON=window.CANON||[];
buildNav('home');
const gnCls=g=>/lean/i.test(g)?'b-lean':/not/i.test(g)?'b-ngn':'b-gn';
const segCls=g=>/lean/i.test(g)?'lean':/not/i.test(g)?'ngn':'gn';
const tot=(k)=>C.reduce((a,g)=>a+(g[k]||0),0);
let filt='all', sort='date';
const GROUPS=[['Matthew','Matthew'],['Mark','Mark'],['Luke','Luke'],['John','John'],['Acts','Acts'],['Paul','Paul & Hebrews'],['OtherNT','Other NT'],['Genesis','Genesis'],['Psalms','Psalms'],['OtherOT','Other OT']];

$('#main').innerHTML=`
<section class="hero">
  <div class="muted notranslate" translate="no" style="color:var(--te)">రహస్య సువార్తలు · Telugu &amp; English</div>
  <h1>Biblical Mirage</h1>
  <p class="lead">Every verse of ${C.length} gospels and revelations that were left out of the Bible — from the Gospel of Thomas to Pistis Sophia — set side by side with the canonical Gospels. Each verse has its own link, a plain-language story, and Bible parallels that open in English (KJV) and in Telugu (Sajeeva Vahini).</p>
  <div class="stats">
    <div class="card stat"><div class="n">${C.length}</div><div class="l">texts</div></div>
    <div class="card stat"><div class="n">${tot('verses').toLocaleString()}</div><div class="l">verses — none left out</div></div>
    <div class="card stat"><div class="n">${tot('parallels').toLocaleString()}</div><div class="l">links to the Bible</div></div>
    <div class="card stat"><div class="n">${tot('sections')}</div><div class="l">sections with a simple story</div></div>
  </div>
</section>

<section class="sec" id="search">
  <h2>🔍 Search every gospel at once</h2>
  <p class="sub">Type a word (<i>kingdom</i>, <i>Mary</i>, <i>light</i>) — or a Bible reference such as <b>Matthew 13</b> or <b>Luke 2:41</b> to see which hidden-gospel verses echo it.</p>
  <input class="search" id="gq" type="search" placeholder="Search all ${tot('verses').toLocaleString()} verses, or type a Bible reference…" aria-label="Search all texts">
  <div class="card results hidden" id="gres"></div>
</section>

<section class="sec" id="library">
  <h2>📚 The library</h2>
  <p class="sub">Choose a text to read it in full. Colours show how Gnostic each text is.</p>
  <div class="filters" id="filters">
    <button data-f="all" class="on">All</button><button data-f="gn">Gnostic</button><button data-f="lean">Gnostic-leaning</button><button data-f="ngn">Not Gnostic</button>
    <span style="flex:1"></span>
    <button data-s="date" class="on">Oldest first</button><button data-s="verses">Longest first</button><button data-s="parallels">Most Bible links</button>
  </div>
  <div class="grid" id="cards"></div>
</section>

<section class="sec" id="timeline">
  <h2>🕰 When were they written?</h2>
  <p class="sub">Approximate dates of writing (CE). Grey bars are the four Bible Gospels, for comparison.</p>
  <div class="card timeline"><div class="tl" id="tl"></div></div>
</section>

<section class="sec" id="matrix">
  <h2>🔗 Which parts of the Bible does each text echo?</h2>
  <p class="sub">Number of verses with a parallel in each part of the Bible. Click a number to see those parallels.</p>
  <div class="card matrix"><table id="mx"></table></div>
</section>

<section class="sec" id="guide">
  <h2>🧭 Investigation guide</h2>
  <p class="sub">Questions historians ask, and which texts to read for them.</p>
  <div class="guide" id="gd"></div>
  <div class="card note-box" style="margin-top:12px"><b>Research note:</b> these texts are not all Gnostic, and they do not carry equal historical weight. Their dates, authorship, manuscripts and relationship to the canonical Gospels differ. Treat each one as evidence for what the community that produced or copied it believed — an alternative account is not automatically older or more reliable.</div>
</section>

<section class="sec" id="about">
  <h2>ℹ️ About the texts and translations</h2>
  <div class="card note-box" style="color:var(--ink)">
    <p><b>Public-domain translations, given word for word:</b> ${C.filter(g=>g.pd).map(g=>`${esc(g.title)} (${esc(g.translator)})`).join('; ')}.</p>
    <p><b>Plain-language paraphrases, complete verse by verse:</b> ${C.filter(g=>!g.pd).map(g=>`${esc(g.title)}`).join('; ')}. Modern translations of these are still under copyright, so the wording here is new; each page links to a free full translation online for checking.</p>
    <p><b>Telugu:</b> press <b>అ తెలుగు</b> to translate any page with Google Translate. Dates are written with <b>CE / BCE</b>; in Telugu they appear as <b>సా.శ.</b> (సామాన్య శకం) and <b>సా.శ.పూ.</b> (సామాన్య శక పూర్వం). Bible links open the Telugu BSI Bible on Sajeeva Vahini.</p>
  </div>
</section>
<footer class="foot">Biblical Mirage · for study and comparison · Bible links: Bible Gateway (KJV) and Sajeeva Vahini (Telugu BSI).</footer>`;

function renderCards(){
  let L=C.filter(g=>filt==='all'||segCls(g.gnostic)===filt);
  L=L.slice().sort((a,b)=>sort==='date'?a.from-b.from:(b[sort]-a[sort]));
  $('#cards').innerHTML=L.map(g=>`<div class="card gcard" onclick="if(!event.target.closest('a'))location.href='${g.href}'">
    <div class="row"><span class="badge ${gnCls(g.gnostic)}">${esc(g.gnostic)}</span><span class="chip" title="${esc(g.date)}">📅 c. ${g.from}–${g.to} CE</span></div>
    <h3>${esc(g.title)}</h3><div class="te notranslate" translate="no">${esc(g.te_title)}</div>
    <div class="sum">${esc(g.summary)}</div>
    <div class="row"><span class="chip">📖 ${esc(g.type)}</span></div>
    <div class="row"><span class="chip"><b>${g.verses}</b> verses</span><span class="chip"><b>${g.parallels}</b> Bible links</span><span class="chip">${g.pd?'Full public-domain text':'Complete paraphrase'}</span></div>
    <div class="row" style="align-items:center"><a class="go" href="${g.href}">Read the whole text →</a><span style="flex:1"></span>${g.pdfs&&g.pdfs.te?`<a class="chip" href="${g.pdfs.te}" download>⬇ తెలుగు</a>`:''}${g.pdfs&&g.pdfs.en?`<a class="chip" href="${g.pdfs.en}" download>⬇ English</a>`:''}</div></div>`).join('');
  finishPage();
}
$$('#filters button').forEach(b=>b.onclick=()=>{
  if(b.dataset.f){filt=b.dataset.f;$$('#filters [data-f]').forEach(x=>x.classList.toggle('on',x===b))}
  else {sort=b.dataset.s;$$('#filters [data-s]').forEach(x=>x.classList.toggle('on',x===b))}
  renderCards();
});

function renderTimeline(){
  const lo=0, hi=500, pct=y=>((y-lo)/(hi-lo)*100).toFixed(2)+'%';
  const rows=CANON.map(c=>({...c,canon:1})).concat(C.slice().sort((a,b)=>a.from-b.from));
  $('#tl').innerHTML=rows.map(r=>`<div class="row ${r.canon?'canon':''}">${r.canon?`<a>${esc(r.title)}</a>`:`<a href="${r.href}" title="${esc(r.title)}">${esc(r.short)}</a>`}
    <div class="track"><div class="seg ${r.canon?'canon':segCls(r.gnostic)}" style="left:${pct(r.from)};width:calc(${pct(r.to)} - ${pct(r.from)})" title="${esc(r.title)}: ${r.from}–${r.to} CE"></div></div></div>`).join('')
    +`<div class="row"><span></span><div class="axis">${[0,100,200,300,400,500].map(y=>`<span>${y} CE</span>`).join('')}</div></div>`;
}
function renderMatrix(){
  const max=Math.max(1,...C.flatMap(g=>GROUPS.map(([k])=>g.groups[k]||0)));
  $('#mx').innerHTML=`<thead><tr><th>Text</th>${GROUPS.map(([,l])=>`<th>${l}</th>`).join('')}</tr></thead><tbody>`+
    C.map(g=>`<tr><td><a href="${g.href}">${esc(g.short)}</a></td>${GROUPS.map(([k])=>{const n=g.groups[k]||0;
      const a=n?Math.min(.85,.12+n/max*.8):0;
      return `<td class="${n?'':'h0'}" style="${n?`background:color-mix(in srgb,var(--par) ${Math.round(a*100)}%,transparent);color:${a>.5?'#fff':'inherit'}`:''}">${n?`<a href="${g.href}#parallels" title="${n} verse(s) of ${esc(g.short)} echo ${k}">${n}</a>`:'·'}</td>`}).join('')}</tr>`).join('')+'</tbody>';
}
function renderGuide(){
  const by=Object.fromEntries(C.map(g=>[g.slug,g]));
  const G=[['Jesus’s actual teachings',['thomas']],['Mary Magdalene’s authority',['mary','philip','pistis']],['Judas and the betrayal',['judas']],['Creation and the Book of Genesis',['john_secret']],['Jesus’s childhood',['infancy_thomas']],['The Virgin Mary traditions',['protevangelion']],['Crucifixion and resurrection',['peter','nicodemus']],['Heaven, hell and the afterlife',['apoc_peter','pistis']],['Women in early Christianity',['mary','pistis'],'Acts of Paul and Thecla (not in this library)'],['Jesus’s trial and descent to the dead',['nicodemus']]];
  $('#gd').innerHTML=G.map(([q,ss,extra])=>`<div class="card g"><b>${esc(q)}</b>${ss.filter(s=>by[s]).map(s=>`<a href="${by[s].href}">${esc(by[s].short)}</a>`).join('')}${extra?`<span class="muted" style="font-size:.85em">${esc(extra)}</span>`:''}</div>`).join('');
}

/* ---------- global search (loads all data files on first use) ---------- */
let loaded=null;
function loadAll(){
  if(loaded) return loaded;
  window.GDATA=window.GDATA||{};
  loaded=Promise.all(C.map(g=>new Promise(res=>{const s=document.createElement('script');s.src=g.data;s.onload=res;s.onerror=res;document.head.append(s)})));
  return loaded;
}
const vid=n=>'v-'+String(n).replace(/[^\w]+/g,'-').replace(/^-|-$/g,'');
function refMatch(par,q){ // q = {book,ch,vs?}
  const p=parseRef(par); if(!p||p.book.toLowerCase()!==q.book.toLowerCase()||p.ch!==q.ch) return false;
  if(!q.vs) return true;
  const m=par.match(/:(\d+)(?:\s*[-–]\s*(\d+))?/); if(!m) return true;
  const a=+m[1], b=+(m[2]||m[1]); return +q.vs>=a&&+q.vs<=b;
}
let sT;
$('#gq').oninput=e=>{clearTimeout(sT);const q=e.target.value.trim();sT=setTimeout(()=>doSearch(q),250)};
async function doSearch(q){
  const box=$('#gres');
  if(q.length<2){box.classList.add('hidden');return}
  box.classList.remove('hidden'); box.innerHTML='<div class="hit muted">Loading all texts…</div>';
  await loadAll();
  const ref=q.match(/^((?:[123]\s?)?[A-Za-z]+(?: of [A-Za-z]+)?)\s+(\d+)(?::(\d+))?$/);
  const hits=[];
  C.forEach(g=>{const d=window.GDATA[g.slug]; if(!d) return;
    d.sections.forEach(s=>s.verses.forEach(v=>{
      if(ref){ const qq={book:ref[1].replace(/^([123])(\S)/,'$1 $2').replace(/\b\w/g,c=>c.toUpperCase()).replace(/ Of /,' of '),ch:ref[2],vs:ref[3]};
        const m=(v.par||[]).filter(p=>refMatch(p,qq)); if(m.length) hits.push({g,v,m});
      } else if(v.t.toLowerCase().includes(q.toLowerCase())) hits.push({g,v});
    }));
  });
  const re=new RegExp('('+q.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')+')','ig');
  const shown=hits.slice(0,200);
  box.innerHTML=`<div class="hit muted">${hits.length} verse${hits.length===1?'':'s'} ${ref?'echo <b>'+esc(q)+'</b>':'contain “'+esc(q)+'”'}${hits.length>200?' — showing the first 200':''}.</div>`+
    (shown.map(h=>{let t=h.v.t.length>320?h.v.t.slice(0,317)+'…':h.v.t; t=ref?esc(t):esc(t).replace(re,'<mark>$1</mark>');
      return `<div class="hit"><div class="w"><a href="${h.g.href}#${vid(h.v.n)}"><b>${esc(h.g.short)} ${esc(h.v.n)}</b></a></div><div>${t}</div>${h.m?`<div>${h.m.map(parPill).join('')}</div>`:''}</div>`}).join('')||'');
  finishPage();
}

renderCards(); renderTimeline(); renderMatrix(); renderGuide(); finishPage();
})();
