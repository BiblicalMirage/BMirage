/* Hidden Gospels Library — shared code: nav bar, theme, font size, Telugu, CE/BCE labels, Bible links */
const $=s=>document.querySelector(s), $$=s=>[...document.querySelectorAll(s)];
const esc=s=>String(s==null?'':s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const store={get(k,d){try{const v=localStorage.getItem('hg:'+k);return v==null?d:JSON.parse(v)}catch(e){return d}},set(k,v){try{localStorage.setItem('hg:'+k,JSON.stringify(v))}catch(e){}}};
function toast(m){let t=$('#toast');if(!t){t=document.createElement('div');t.id='toast';t.className='toast';document.body.append(t)}t.textContent=m;t.classList.add('show');clearTimeout(t._t);t._t=setTimeout(()=>t.classList.remove('show'),1800)}

/* ---------- theme + font size ---------- */
(function(){const th=store.get('theme',null); if(th) document.documentElement.dataset.theme=th; document.documentElement.style.setProperty('--fs',store.get('fs',1));})();
function cycleTheme(){const r=document.documentElement;const dark=r.dataset.theme?r.dataset.theme==='dark':matchMedia('(prefers-color-scheme:dark)').matches;r.dataset.theme=dark?'light':'dark';store.set('theme',r.dataset.theme)}
function fontStep(d){let f=+store.get('fs',1);f=Math.min(1.4,Math.max(.85,Math.round((f+d)*100)/100));store.set('fs',f);document.documentElement.style.setProperty('--fs',f)}

/* ---------- nav bar ---------- */
function buildNav(active,opts){ opts=opts||{};
  const cat=window.CATALOG||[];
  const links=[`<a href="index.html" class="${active==='home'?'on':''}">🏠 Dashboard</a>`,`<a href="pamphlets.html" class="${active==='pamphlets'?'on':''}">📄 Pamphlets · కరపత్రాలు</a>`]
    .concat(cat.map(g=>`<a href="${g.href}" class="${active===g.slug?'on':''}">${esc(g.short)}</a>`));
  const sel=[`<option value="index.html">🏠 Dashboard — all gospels</option>`,`<option value="pamphlets.html" ${active==='pamphlets'?'selected':''}>📄 Pamphlets · కరపత్రాలు</option>`].concat(cat.map(g=>`<option value="${g.href}" ${active===g.slug?'selected':''}>${esc(g.title)}</option>`));
  const h=document.createElement('header'); h.className='top';
  h.innerHTML=`<div class="bar">
    <a class="brand notranslate" translate="no" href="index.html">📜 Hidden <span>Gospels</span></a>
    <nav class="gnav" aria-label="Gospels">${links.join('')}</nav>
    <select class="navsel notranslate" translate="no" aria-label="Go to a gospel">${sel.join('')}</select>
    <div class="tools">
      <button class="ibtn notranslate" translate="no" id="teBtn" title="Translate this whole page into Telugu">అ తెలుగు</button>
      <button class="ibtn" id="fsDown" title="Smaller text" aria-label="Smaller text">A−</button>
      <button class="ibtn" id="fsUp" title="Larger text" aria-label="Larger text">A+</button>
      <button class="ibtn" id="theme" title="Light / dark" aria-label="Light or dark theme">◐</button>
    </div></div><div id="gt"></div>`;
  document.body.prepend(h);
  $('.navsel').onchange=e=>location.href=e.target.value;
  $('#fsDown').onclick=()=>fontStep(-.05); $('#fsUp').onclick=()=>fontStep(.05); $('#theme').onclick=cycleTheme;
  if(!opts.native) $('#teBtn').onclick=()=>{ if(TE.on){teCookie(null);location.reload();return} TE.on=true;teCookie('/en/te');teBtnUI();setEra();loadGT();pickTe();toast('Translating into Telugu…') };
  const on=$('.gnav a.on'); if(on) on.scrollIntoView({inline:'center',block:'nearest'});
  if(TE.on&&!opts.native){teBtnUI();loadGT()}
}

/* ---------- Telugu (Google Translate, whole page) ---------- */
const TE={on:/googtrans=\/en\/te/.test(document.cookie)};
function teCookie(val){
  const hs=[location.hostname,'.'+location.hostname.split('.').slice(-2).join('.')];
  const exp=val?'':';expires=Thu, 01 Jan 1970 00:00:00 GMT';
  document.cookie='googtrans='+(val||'')+';path=/'+exp;
  if(location.hostname) hs.forEach(h=>document.cookie='googtrans='+(val||'')+';path=/;domain='+h+exp);
}
function loadGT(){
  if(window.__gtLoaded) return; window.__gtLoaded=1;
  window.gtInit=()=>new google.translate.TranslateElement({pageLanguage:'en',includedLanguages:'te,en',autoDisplay:false},'gt');
  const s=document.createElement('script'); s.src='https://translate.google.com/translate_a/element.js?cb=gtInit';
  s.onerror=()=>{toast('Translation needs an internet connection');TE.on=false;teBtnUI()};
  document.head.appendChild(s);
}
function pickTe(n=0){
  const c=document.querySelector('#gt select.goog-te-combo');
  if(c&&[...c.options].some(o=>o.value==='te')){c.value='te';c.dispatchEvent(new Event('change'));return}
  if(n<60) setTimeout(()=>pickTe(n+1),250); else toast('Could not reach Google Translate');
}
function teBtnUI(){const b=$('#teBtn'); if(!b) return; b.classList.toggle('on',TE.on); b.textContent=TE.on?'A English':'అ తెలుగు'; b.title=TE.on?'Back to English':'Translate this whole page into Telugu'}

/* ---------- CE / BCE  →  సా.శ. / సా.శ.పూ. in Telugu ---------- */
// సా.శ. = సామాన్య శకం (Common Era), సా.శ.పూ. = సామాన్య శక పూర్వం (Before Common Era)
function eraWrap(root){
  const re=/(\d[\d,]*(?:st|nd|rd|th)?(?:\s?[–-]\s?\d[\d,]*(?:st|nd|rd|th)?)?s?(?:\s(?:century|centuries))?)\s(BCE|CE)\b/g, nodes=[];
  const w=document.createTreeWalker(root,NodeFilter.SHOW_TEXT,{acceptNode:n=>/\d\S*(?:\scentur(?:y|ies))?\s(B?CE)\b/.test(n.nodeValue)&&!n.parentNode.closest('script,style,textarea,.era')?1:3});
  while(w.nextNode()) nodes.push(w.currentNode);
  nodes.forEach(n=>{
    const f=document.createDocumentFragment(); let last=0,s=n.nodeValue,m; re.lastIndex=0;
    while((m=re.exec(s))){
      f.append(s.slice(last,m.index));
      const sp=document.createElement('span'); sp.className='era notranslate'; sp.setAttribute('translate','no');
      const pre=m[2]==='BCE'?'సా.శ.పూ. ':'సా.శ. ';
      let num=m[1];
      const cent=/centur/.test(num);
      num=num.replace(/\s?centur(?:y|ies)/,'').replace(/(\d)(?:st|nd|rd|th)/g,'$1');
      const te=pre+(cent?num+' శతాబ్దం':num.replace(/s$/,'లు'));
      sp.dataset.en=m[0]; sp.dataset.te=te; sp.textContent=TE.on?te:m[0]; f.append(sp); last=re.lastIndex;
    }
    f.append(s.slice(last)); n.replaceWith(f);
  });
}
function setEra(){$$('.era').forEach(e=>e.textContent=TE.on?e.dataset.te:e.dataset.en)}

/* ---------- Bible links: Bible Gateway (English, KJV) + Sajeeva Vahini (Telugu BSI) ---------- */
const SV_SLUG={'psalm':'psalms','song of songs':'song-of-solomon'};
function parseRef(ref){const m=String(ref).match(/^((?:[123] )?[A-Z][A-Za-z]+(?: of [A-Z][a-z]+)?)\s+(\d+)(?::(\d+))?/);return m?{book:m[1],ch:m[2],vs:m[3]||'1'}:null}
function bibleUrls(ref){
  const p=parseRef(ref); if(!p) return null;
  const slug=(SV_SLUG[p.book.toLowerCase()]||p.book.toLowerCase()).replace(/ /g,'-');
  return {en:`https://www.biblegateway.com/passage/?search=${encodeURIComponent(ref.replace(/–/g,'-'))}&version=KJV`,
          te:`https://www.sajeevavahini.com/mobile-bible/telugu-bible-bsi/${slug}/${p.ch}/${p.vs}`};
}
function parPill(ref){
  const u=bibleUrls(ref); if(!u) return `<span class="par"><span class="r">${esc(ref)}</span></span>`;
  return `<span class="par"><span class="r notranslate" translate="no">${esc(ref)}</span><a href="${u.en}" target="_blank" rel="noopener" title="Read ${esc(ref)} in English (KJV, Bible Gateway)">EN ↗</a><a class="tel notranslate" translate="no" href="${u.te}" target="_blank" rel="noopener" title="${esc(ref)} — తెలుగు బైబిల్ (Sajeeva Vahini)">తెలుగు ↗</a></span>`;
}
function bibleGroup(ref){const b=(parseRef(ref)||{}).book||'';
  if(['Matthew','Mark','Luke','John'].includes(b)) return b;
  if(b==='Acts') return 'Acts';
  if(/Romans|Corinthians|Galatians|Ephesians|Philippians|Colossians|Thessalonians|Timothy|Titus|Philemon|Hebrews/.test(b)) return 'Paul';
  if(/James|Peter|Jude|Revelation|^[123] John$/.test(b)) return 'OtherNT';
  if(b==='Psalms') return 'Psalms';
  if(b==='Genesis') return 'Genesis';
  return b?'OtherOT':'';
}

function finishPage(){ eraWrap(document.body); setEra(); }
