/* Biblical Mirage — shared code: nav bar, theme, font size, Tamil, CE/BCE labels, Bible links */
const $=s=>document.querySelector(s), $$=s=>[...document.querySelectorAll(s)];
const esc=s=>String(s==null?'':s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const store={get(k,d){try{const v=localStorage.getItem('hg:'+k);return v==null?d:JSON.parse(v)}catch(e){return d}},set(k,v){try{localStorage.setItem('hg:'+k,JSON.stringify(v))}catch(e){}}};
function toast(m){let t=$('#toast');if(!t){t=document.createElement('div');t.id='toast';t.className='toast';document.body.append(t)}t.textContent=m;t.classList.add('show');clearTimeout(t._t);t._t=setTimeout(()=>t.classList.remove('show'),1800)}

/* ---------- regional language of this copy of the site (te = root site; kn/hi/ta = sub-folders) ---------- */
const RL=window.RL||'te';
const RLS={te:{n:'\u0c24\u0c46\u0c32\u0c41\u0c17\u0c41',e:'Tamil',sp:'te-IN',sv:0,dir:''},kn:{n:'\u0c95\u0ca8\u0ccd\u0ca8\u0ca1',e:'Kannada',sp:'kn-IN',sv:21,dir:'kn/'},hi:{n:'\u0939\u093f\u0928\u094d\u0926\u0940',e:'Hindi',sp:'hi-IN',sv:18,dir:'hi/'},ta:{n:'\u0ba4\u0bae\u0bbf\u0bb4\u0bcd',e:'Tamil',sp:'ta-IN',sv:42,dir:'ta/'}};
const RL_LIVE=window.RL_LIVE||['te','kn','hi','ta'];
const OLDBIB=Object.assign({year:'1881',view:p=>`https://archive.org/details/holybiblecontain00madr/page/n${p-1}/mode/1up`,img:p=>`https://archive.org/download/holybiblecontain00madr/page/n${p-1}_w1100.jpg`,pageimg:n=>`img/boothulu/pages/p${n}.jpg`,max:1330},window.OLDBIB||{});
/* PDF path for section dir/id in language l ('te' = regional, 'en', 'both'); tf = Tamil font suffix (root site only) */
function pdfPath(dir,id,l,tf){ if(RL==='te') return l==='en'?`${dir}/${id}_en.pdf`:`${dir}/${id}_${l}${tf?'_'+tf:''}.pdf`;
  return l==='en'?`../${dir}/${id}_en.pdf`:`${dir}/${id}_${l==='te'?RL:'both'}.pdf`; }
function langHref(code){ // same page in another regional language
  const f=(location.pathname.split('/').pop()||'index.html')+location.search+location.hash;
  return (RL==='te'?'':'../')+RLS[code].dir+f; }

/* ---------- theme + font size ---------- */
(function(){const th=store.get('theme',null); if(th) document.documentElement.dataset.theme=th; document.documentElement.style.setProperty('--fs',store.get('fs',1));})();
function cycleTheme(){const r=document.documentElement;const dark=r.dataset.theme?r.dataset.theme==='dark':matchMedia('(prefers-color-scheme:dark)').matches;r.dataset.theme=dark?'light':'dark';store.set('theme',r.dataset.theme)}
function fontStep(d){let f=+store.get('fs',1);f=Math.min(1.4,Math.max(.85,Math.round((f+d)*100)/100));store.set('fs',f);document.documentElement.style.setProperty('--fs',f)}

/* ---------- Tamil font (site-wide, chosen by the reader) ---------- */
const TE_FONTS={te:['Mandali','Mallanna','NTR','Suranna','Gidugu','Ramaraja','Tenali Ramakrishna','Gurajada'],kn:['Noto Sans Kannada','Baloo Tamma 2','Hubballi'],hi:['Noto Sans Devanagari','Mukta','Hind','Tiro Devanagari Hindi'],ta:['Noto Sans Tamil','Mukta Malar','Catamaran','Hind Madurai']}[RL];
const FKEY=RL==='te'?'tefont':'tefont_'+RL, F0=TE_FONTS[0];
function applyFont(f){
  if(!TE_FONTS.includes(f)) f=F0;
  const id='gf-'+f.replace(/ /g,'');
  if(!document.getElementById(id)){const l=document.createElement('link');l.id=id;l.rel='stylesheet';l.href='https://fonts.googleapis.com/css2?family='+f.replace(/ /g,'+')+'&display=swap';document.head.append(l)}
  document.documentElement.style.setProperty('--tefont',`'${f}'`); store.set(FKEY,f);
}
applyFont(store.get(FKEY,F0));

/* ---------- nav bar ---------- */
function buildNav(active,opts){ opts=opts||{};
  const cat=window.CATALOG||[], isG=cat.some(g=>g.slug===active);
  const L=(href,key,label,sub)=>`<a href="${href}" class="nl ${active===key?'on':''}">${label}${sub?`<small>${sub}</small>`:''}</a>`;
  const gcard=g=>`<a href="${g.href}" class="gi ${active===g.slug?'on':''}"><b>${esc(g.title||g.short)}</b><span class="tef notranslate" translate="no">${esc(g.te_title||'')}</span><em>${esc(((g.date||'').match(/(?:c\.\s*)?\d[\d–-]*(?:st|nd|rd|th)?(?:[–-]\d+(?:st|nd|rd|th)?)?\s*(?:century\s*)?B?CE/)||[''])[0])}</em></a>`;
  const nav=`<nav class="mnav" id="mnav" aria-label="Site">
    ${L('index.html','home','🏠 Home','முகப்பு')}
    <div class="dd ${isG?'on':''}"><button class="nl ddb" aria-expanded="false">📚 Gospels<small>நற்செய்திகள் ▾</small></button>
      <div class="ddp mega"><div class="ddh">${cat.length} hidden gospels · பைபிளில் சேர்க்கப்படாத நற்செய்திகள் <a href="index.html#library">Library →</a></div><div class="ggrid">${cat.map(gcard).join('')}</div></div></div>
    <div class="dd ${active==='pamphlets'?'on':''}"><button class="nl ddb" aria-expanded="false">📄 Pamphlets<small>பிரசுரங்கள் ▾</small></button>
      <div class="ddp"><a href="pamphlets.html#cat-all">📄 All pamphlets · அனைத்துப் பிரசுரங்கள்</a><a href="pamphlets.html#cat-contra">⚔ Contradiction leaflets · முரண்பாட்டுப் பிரசுரங்கள்</a><a href="pamphlets.html#cat-boothulu">🔞 Aabaasam leaflets · ஆபாசப் பிரசுரங்கள்</a></div></div>
    ${L('contradictions.html','contra','⚔ Contradictions','முரண்பாடுகள்')}
    ${L('family.html','family','👪 Families','குடும்பங்கள்')}
    ${L('boothulu.html','boothulu','🔞 Aabaasam','பைபிள் ஆபாசங்கள்')}
    ${L('guide.html','guide','❓ Guide','உதவி')}
  </nav>`;
  const h=document.createElement('header'); h.className='top';
  h.innerHTML=`<div class="bar">
    <a class="brand notranslate" translate="no" href="index.html">📜 Biblical <span>Mirage</span></a>
    ${nav}
    <div class="tools">
      <select class="ibtn rlsel notranslate" translate="no" id="rlSel" title="Language" aria-label="Site language">${RL_LIVE.map(c=>`<option value="${c}" ${c===RL?'selected':''}>${RLS[c].n} + English</option>`).join('')}</select>
      <button class="ibtn notranslate" translate="no" id="teBtn" title="Translate this whole page into Tamil">அ தமிழ்</button>
      <div class="dd tdd"><button class="ibtn ddb aab notranslate" translate="no" id="aaBtn" aria-expanded="false" title="Text size, font, theme" aria-label="Display settings">Aa ▾</button>
      <div class="ddp tpanel" id="tpanel">
        <select class="ibtn fontsel notranslate" translate="no" id="fontSel" title="தமிழ் எழுத்துரு · Tamil font" aria-label="Tamil font">${TE_FONTS.map(f=>`<option value="${f}" ${store.get(FKEY,F0)===f?'selected':''} style="font-family:'${f}'">அ ${f}</option>`).join('')}</select>
        <span class="seg"><button class="ibtn" id="fsDown" title="Smaller text" aria-label="Smaller text">A−</button><button class="ibtn" id="fsUp" title="Larger text" aria-label="Larger text">A+</button><button class="ibtn" id="theme" title="Light / dark" aria-label="Light or dark theme">◐</button></span>
      </div></div>
      <button class="ibtn hamb" id="hamb" aria-label="Menu" aria-controls="mnav" aria-expanded="false">☰</button>
    </div></div>
    <div class="sbar"><div class="gs"><span class="gsi">🔍</span><input type="search" id="topq" autocomplete="off" placeholder="தேடுங்கள் · Search — யூதாஸ், Goliath, மத்தேயு 27…" aria-label="Search the whole site"><div id="topres" class="topres" role="listbox"></div></div></div>
    <div id="gt"></div>`;
  document.body.prepend(h);
  const closeAll=()=>$$('.dd.open').forEach(d=>{d.classList.remove('open');d.querySelector('.ddb').setAttribute('aria-expanded','false')});
  $$('.ddb').forEach(b=>b.onclick=e=>{e.stopPropagation();const d=b.parentNode,o=!d.classList.contains('open');closeAll();if(o){d.classList.add('open');b.setAttribute('aria-expanded','true')}});
  document.addEventListener('click',e=>{if(!e.target.closest('.dd'))closeAll()});
  document.addEventListener('keydown',e=>{if(e.key==='Escape'){closeAll();h.classList.remove('menu')}});
  $('#hamb').onclick=()=>{const o=h.classList.toggle('menu');$('#hamb').setAttribute('aria-expanded',o);$('#hamb').textContent=o?'✕':'☰'};
  // one-row nav or hamburger? decided by measuring, so long labels (kn/hi/ta, Google Translate, A+) never overlap
  const bar=h.querySelector('.bar'), mnav=h.querySelector('.mnav'); let fitQ=0;
  const fitNav=()=>{fitQ=0;
    h.classList.remove('compact','narrow');
    {const tb=$('#teBtn'),tw=h.querySelector('.tdd'); if(tb.parentNode!==tw.parentNode) tw.parentNode.insertBefore(tb,tw)}
    const tools=h.querySelector('.tools'), br=h.querySelector('.brand');
    const need=br.offsetWidth+tools.offsetWidth+[...mnav.children].reduce((a,c)=>a+c.offsetWidth,0)+60;
    if(mnav.scrollWidth>mnav.clientWidth+1||bar.scrollWidth>bar.clientWidth+1||need>bar.clientWidth) h.classList.add('compact');
    if(h.classList.contains('compact')&&bar.clientWidth<560) h.classList.add('narrow');
    const tb=$('#teBtn'), tp=$('#tpanel'), tw=h.querySelector('.tdd');
    if(h.classList.contains('narrow')){ if(tb.parentNode!==tp) tp.prepend(tb) } else if(tb.parentNode!==tw.parentNode) tw.parentNode.insertBefore(tb,tw);
    if(!h.classList.contains('compact')&&h.classList.contains('menu')){h.classList.remove('menu');$('#hamb').textContent='☰';$('#hamb').setAttribute('aria-expanded','false')}};
  const fitSoon=()=>{if(!fitQ)fitQ=requestAnimationFrame(fitNav)};
  fitNav(); window.addEventListener('resize',fitSoon); document.fonts&&document.fonts.ready.then(fitSoon);
  document.addEventListener('tefont',fitSoon);
  new MutationObserver(fitSoon).observe(mnav,{subtree:true,characterData:true,childList:true});
  $('#rlSel').onchange=e=>{location.href=langHref(e.target.value)};
  $('#fontSel').onchange=e=>{applyFont(e.target.value);document.dispatchEvent(new CustomEvent('tefont',{detail:e.target.value}));toast('தமிழ் எழுத்துரு: '+e.target.value)};
  topSearch();
  if(TE.on) document.documentElement.classList.add('te-on');
  maybeWelcome();
  $('#fsDown').onclick=()=>{fontStep(-.05);fitSoon()}; $('#fsUp').onclick=()=>{fontStep(.05);fitSoon()}; $('#theme').onclick=cycleTheme;
  if(!opts.native) $('#teBtn').onclick=()=>{ if(TE.on){teCookie(null);location.reload();return} TE.on=true;teCookie('/en/'+RL);teBtnUI();setEra();loadGT();pickTe();toast('Translating into Tamil…') };
  if(TE.on&&!opts.native){teBtnUI();loadGT()}
}

/* ---------- Tamil (Google Translate, whole page) ---------- */
const TE={on:new RegExp('googtrans=/en/'+RL).test(document.cookie)};
function teCookie(val){
  const hs=[location.hostname,'.'+location.hostname.split('.').slice(-2).join('.')];
  const exp=val?'':';expires=Thu, 01 Jan 1970 00:00:00 GMT';
  document.cookie='googtrans='+(val||'')+';path=/'+exp;
  if(location.hostname) hs.forEach(h=>document.cookie='googtrans='+(val||'')+';path=/;domain='+h+exp);
}
function loadGT(){
  if(window.__gtLoaded) return; window.__gtLoaded=1;
  window.gtInit=()=>new google.translate.TranslateElement({pageLanguage:'en',includedLanguages:RL+',en',autoDisplay:false},'gt');
  const s=document.createElement('script'); s.src='https://translate.google.com/translate_a/element.js?cb=gtInit';
  s.onerror=()=>{toast('Translation needs an internet connection');TE.on=false;teBtnUI()};
  document.head.appendChild(s);
}
function pickTe(n=0){
  const c=document.querySelector('#gt select.goog-te-combo');
  if(c&&[...c.options].some(o=>o.value===RL)){c.value=RL;c.dispatchEvent(new Event('change'));return}
  if(n<60) setTimeout(()=>pickTe(n+1),250); else toast('Could not reach Google Translate');
}
function teBtnUI(){const b=$('#teBtn'); if(!b) return; b.classList.toggle('on',TE.on); b.textContent=TE.on?'A English':'அ தமிழ்'; b.title=TE.on?'Back to English':'Translate this whole page into Tamil'}

/* ---------- CE / BCE  →  பொ.ச. / பொ.ச.மு. in Tamil ---------- */
// பொ.ச. = பொது சகாப்தம் (Common Era), பொ.ச.மு. = பொது சகாப்தத்திற்கு முன் (Before Common Era)
function eraWrap(root){
  const re=/(\d[\d,]*(?:st|nd|rd|th)?(?:\s?[–-]\s?\d[\d,]*(?:st|nd|rd|th)?)?s?(?:\s(?:century|centuries))?)\s(BCE|CE)\b/g, nodes=[];
  const w=document.createTreeWalker(root,NodeFilter.SHOW_TEXT,{acceptNode:n=>/\d\S*(?:\scentur(?:y|ies))?\s(B?CE)\b/.test(n.nodeValue)&&!n.parentNode.closest('script,style,textarea,.era')?1:3});
  while(w.nextNode()) nodes.push(w.currentNode);
  nodes.forEach(n=>{
    const f=document.createDocumentFragment(); let last=0,s=n.nodeValue,m; re.lastIndex=0;
    while((m=re.exec(s))){
      f.append(s.slice(last,m.index));
      const sp=document.createElement('span'); sp.className='era notranslate'; sp.setAttribute('translate','no');
      const pre=m[2]==='BCE'?'பொ.ச.மு. ':'பொ.ச. ';
      let num=m[1];
      const cent=/centur/.test(num);
      num=num.replace(/\s?centur(?:y|ies)/,'').replace(/(\d)(?:st|nd|rd|th)/g,'$1');
      const te=pre+(cent?num+' நூற்றாண்டு':num.replace(/s$/,'கள்'));
      sp.dataset.en=m[0]; sp.dataset.te=te; sp.textContent=TE.on?te:m[0]; f.append(sp); last=re.lastIndex;
    }
    f.append(s.slice(last)); n.replaceWith(f);
  });
}
function setEra(){$$('.era').forEach(e=>e.textContent=TE.on?e.dataset.te:e.dataset.en)}

/* ---------- Bible links: Bible Gateway (English, KJV) + Sajeeva Vahini (Tamil BSI) ---------- */
const BK=['Genesis','Exodus','Leviticus','Numbers','Deuteronomy','Joshua','Judges','Ruth','1 Samuel','2 Samuel','1 Kings','2 Kings','1 Chronicles','2 Chronicles','Ezra','Nehemiah','Esther','Job','Psalms','Proverbs','Ecclesiastes','Song of Solomon','Isaiah','Jeremiah','Lamentations','Ezekiel','Daniel','Hosea','Joel','Amos','Obadiah','Jonah','Micah','Nahum','Habakkuk','Zephaniah','Haggai','Zechariah','Malachi','Matthew','Mark','Luke','John','Acts','Romans','1 Corinthians','2 Corinthians','Galatians','Ephesians','Philippians','Colossians','1 Thessalonians','2 Thessalonians','1 Timothy','2 Timothy','Titus','Philemon','Hebrews','James','1 Peter','2 Peter','1 John','2 John','3 John','Jude','Revelation'];
const SV_SLUG={'psalm':'psalms','song of songs':'song-of-solomon'};
function parseRef(ref){const m=String(ref).match(/^((?:[123] )?[A-Z][A-Za-z]+(?: of [A-Z][a-z]+)?)\s+(\d+)(?::(\d+))?/);return m?{book:m[1],ch:m[2],vs:m[3]||'1'}:null}
function bibleUrls(ref){
  const p=parseRef(ref); if(!p) return null;
  const slug=(SV_SLUG[p.book.toLowerCase()]||p.book.toLowerCase()).replace(/ /g,'-');
  return {en:`https://www.biblegateway.com/passage/?search=${encodeURIComponent(ref.replace(/–/g,'-'))}&version=KJV`,
          te:RL==='te'?`https://www.sajeevavahini.com/mobile-bible/telugu-bible-bsi/${slug}/${p.ch}/${p.vs}`:`https://sajeevavahini.com/bible/?booknumber=${BK.indexOf(p.book)+1}&chapterid=${p.ch}&b1=${RLS[RL].sv}&b2=1&versenumber=${p.vs}`};
}
function parPill(ref){
  const u=bibleUrls(ref); if(!u) return `<span class="par"><span class="r">${esc(ref)}</span></span>`;
  return `<span class="par"><span class="r notranslate" translate="no">${esc(ref)}</span><a href="${u.en}" target="_blank" rel="noopener" title="Read ${esc(ref)} in English (KJV, Bible Gateway)">Bible Gateway ↗</a><a class="tel notranslate" translate="no" href="${u.te}" target="_blank" rel="noopener" title="${esc(ref)} — தமிழ் பைபிள் (Sajeeva Vahini)">சஜீவ வாஹினி ↗</a></span>`;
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

/* ---------- first-visit welcome guide ---------- */
function maybeWelcome(){
  if(store.get('welcomed',false)||/guide\.html/.test(location.pathname)) return;
  const d=document.createElement('div'); d.className='welcome'; d.setAttribute('role','dialog'); d.setAttribute('aria-label','Welcome');
  d.innerHTML=`<div class="wbox"><h2>📜 Biblical Mirage-க்கு வரவேற்பு · Welcome</h2>
   <ol>
    <li><b>🏠 Dashboard</b> — பைபிளில் சேர்க்கப்படாத 11 நற்செய்திகள்; ஏதாவது ஒன்றைத் தேர்ந்தெடுத்து முழுமையாகப் படியுங்கள். <span>11 gospels left out of the Bible — pick one and read it all.</span></li>
    <li><b>📄 Pamphlets · பிரசுரங்கள்</b> — பிரிவு வாரியாக பைபிள் கேள்விப் பிரசுரங்கள்; ஆன்லைனில் படியுங்கள் அல்லது PDF பதிவிறக்குங்கள். <span>Bible-question pamphlets by category — read online or download PDFs.</span></li>
    <li><b>⚔ Contradictions · முரண்பாடுகள்</b> — பைபிள் முரண்பாடுகள், ஒவ்வொரு வசனமும் பழைய (1914) & புதிய மொழிபெயர்ப்புகளுடன்; 🎤 பேசித் தேடுங்கள். <span>Bible contradictions with old and new translations; search by voice.</span></li>
    <li><b>அ தமிழ் / A English</b> — மொழியை மாற்றுங்கள்; <b>அ Noto ▾</b> — உங்களுக்குப் பிடித்த தமிழ் எழுத்துருவைத் தேர்ந்தெடுங்கள். <span>Switch language and choose your Tamil font.</span></li>
    <li><b>EN ↗ · சஜீவ வாஹினி ↗ · Bible Gateway ↗</b> — ஒவ்வொரு வசனத்தையும் உங்கள் பைபிளில் சரிபாருங்கள். <span>Check every verse in your own Bible.</span></li>
    <li><b>🔗</b> எந்த வசனத்தின் இணைப்பையும் நகலெடுத்துப் பகிருங்கள். <span>Copy a link to any verse and share it.</span></li>
   </ol>
   <div class="wact"><button class="btn" id="wGo">படிக்கத் தொடங்குங்கள் · Start reading</button><a class="btn ghost" href="guide.html">முழு வழிகாட்டி · Full guide</a></div></div>`;
  document.body.append(d);
  const close=()=>{store.set('welcomed',true);d.remove()};
  d.querySelector('#wGo').onclick=close; d.onclick=e=>{if(e.target===d) close()};
}

function finishPage(){ eraWrap(document.body); setEra(); }

/* ---------- 🎤 voice search (Tamil / English) for every search box ---------- */
const SR=window.SpeechRecognition||window.webkitSpeechRecognition;
function micify(inp,compact){
  if(!inp||inp.dataset.mic) return; inp.dataset.mic=1;
  const g=document.createElement('span'); g.className='micg notranslate'; g.setAttribute('translate','no');
  g.innerHTML=`<button type="button" class="mic" data-ml="${RLS[RL].sp}" title="தமிழில் பேசித் தேடுங்கள் · Speak in Tamil">🎤 ${compact?'த':'தமிழ்'}</button><button type="button" class="mic" data-ml="en-IN" title="Speak in English to search">🎤 ${compact?'EN':'English'}</button>`;
  if(compact) g.classList.add('cmp');
  inp.insertAdjacentElement('afterend',g);
  let rec=null;
  g.querySelectorAll('.mic').forEach(b=>b.onclick=()=>{
    if(!SR){toast('இந்த உலாவியில் மைக் தேடல் இல்லை — Chrome / Edge / Safari பயன்படுத்துங்கள் · Voice search needs Chrome, Edge or Safari');return}
    if(rec){rec.abort();return}
    rec=new SR(); rec.lang=b.dataset.ml; rec.interimResults=true; rec.maxAlternatives=1;
    b.classList.add('rec'); toast(b.dataset.ml!=='en-IN'?'🎤 பேசுங்கள்…':'🎤 Speak now…');
    rec.onresult=e=>{let t='';for(const r of e.results) t+=r[0].transcript; inp.value=t.trim(); inp.dispatchEvent(new Event('input',{bubbles:true}))};
    rec.onerror=e=>toast(e.error==='not-allowed'?'மைக் அனுமதி தாருங்கள் · Allow the microphone':'🎤 '+e.error);
    rec.onend=()=>{b.classList.remove('rec');rec=null;inp.focus()};
    rec.start();
  });
}
function micifyAll(){$$('input[type="search"]').forEach(i=>micify(i,i.id==='topq'))}
window.addEventListener('load',()=>{micifyAll();setTimeout(micifyAll,800)});

/* ---------- 📱 Android app download card (dashboard only; hidden inside the app) ---------- */
function appCard(){
  const grid=document.querySelector('.hubgrid'); if(!grid||document.querySelector('.appdl')||/BiblicalMirageApp/.test(navigator.userAgent)) return;
  const APK='https://github.com/BiblicalMirage/BMirage/releases/latest/download/BiblicalMirage.apk';
  const T={te:['📱 ఆండ్రాయిడ్ యాప్','మొత్తం సైట్ మీ ఫోన్‌లో — ఇంటర్నెట్ లేకుండానే படியுங்கள்.','APK డౌన్‌లోడ్',['APK డౌన్‌లోడ్ చేయండి','డౌన్‌లోడ్ அయిన ఫైల్‌ను தరవండి','“ఈ మూలం నుండి அనుమతించు” ఆన్ చేయండి','ఇన్‌స్టాల్ నొక్కండి']],
    kn:['📱 ಆಂಡ್ರಾಯ್ಡ್ ಆ್ಯಪ್','ಇಡೀ ಸೈಟ್ ನಿಮ್ಮ ಫೋನ್‌ನಲ್ಲಿ — ಇಂಟರ್ನೆಟ್ ಇಲ್ಲದೆಯೂ ಓದಿ.','APK ಡೌನ್‌ಲೋಡ್',['APK ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ','ಡೌನ್‌ಲೋಡ್ ಆದ ಫೈಲ್ ತೆರೆಯಿರಿ','“ಈ ಮೂಲದಿಂದ ಅನುಮತಿಸಿ” ಆನ್ ಮಾಡಿ','ಇನ್‌ಸ್ಟಾಲ್ ಒತ್ತಿರಿ']],
    hi:['📱 एंड्रॉइड ऐप','पूरी साइट आपके फ़ोन में — बिना इंटरनेट के भी पढ़ें।','APK डाउनलोड',['APK डाउनलोड करें','डाउनलोड हुई फ़ाइल खोलें','“इस स्रोत से अनुमति दें” चालू करें','इंस्टॉल दबाएँ']],
    ta:['📱 ஆண்ட்ராய்டு செயலி','முழு தளமும் உங்கள் போனில் — இணையம் இல்லாமலும் படியுங்கள்.','APK பதிவிறக்கம்',['APK-ஐப் பதிவிறக்குங்கள்','பதிவிறக்கிய கோப்பைத் திறங்கள்','“இந்த மூலத்திலிருந்து அனுமதி” என்பதை இயக்குங்கள்','நிறுவு என்பதை அழுத்துங்கள்']]};
  const E=['Android app','The native app: contradictions with the verses side by side, hidden gospels, family trees and storybooks, pamphlets. Desert Cult day & night themes, works without internet. Free and open source.','Download APK',['Download the APK','Open the downloaded file','Allow installs from this source','Tap Install — it also updates the earlier app']];
  const t=T[RL]||T.te;
  if(!document.getElementById('appdlcss')){const st=document.createElement('style'); st.id='appdlcss'; st.textContent=`
.appdl{position:relative;overflow:hidden;display:grid;grid-template-columns:auto 1fr auto;gap:14px 18px;align-items:center;margin:4px 0 16px;padding:16px 18px;border-radius:18px;color:#fff6e6;
 background:radial-gradient(circle at 96% 4%,#f6c35c 0 22px,rgba(246,195,92,.35) 23px,transparent 60px),linear-gradient(160deg,#2a1d3a 0%,#8e3b1e 55%,#d9a35e 100%);box-shadow:0 8px 26px rgba(90,40,10,.25)}
.appdl:after{content:'';position:absolute;left:0;right:0;bottom:0;height:38px;pointer-events:none;opacity:.55;background:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 400 40' preserveAspectRatio='none'%3E%3Cpath d='M0 22C70 8 130 12 200 26s130 6 200-8v22H0z' fill='%23f1d6a0'/%3E%3C/svg%3E") bottom/100% 100% no-repeat}
.appdl .ai{font-size:2.6em;line-height:1;filter:drop-shadow(0 2px 4px rgba(0,0,0,.3))}
.appdl h3{margin:0;font-family:var(--serif);font-size:1.35em}.appdl h3 small{display:block;font-family:var(--sans);font-size:.62em;opacity:.85;font-weight:500}
.appdl p{margin:3px 0 0;font-size:.9em;opacity:.95}.appdl p.en{opacity:.8;font-size:.84em}
.appdl ol{grid-column:1/-1;margin:0;padding:10px 12px 10px 30px;background:rgba(20,10,5,.28);border-radius:12px;font-size:.86em;position:relative;z-index:1}
.appdl ol li span{opacity:.75;font-size:.92em}
.appdl .abtn{position:relative;z-index:1;display:inline-flex;align-items:center;gap:6px;white-space:nowrap;text-decoration:none;font-weight:700;color:#3a1a08;background:linear-gradient(180deg,#ffe3a6,#f0b552);border-radius:999px;padding:10px 18px;box-shadow:0 2px 0 #9c5a1a,0 6px 16px rgba(0,0,0,.25)}
@media (max-width:640px){.appdl{grid-template-columns:auto 1fr}.appdl .abtn{grid-column:1/-1;justify-content:center}}`; document.head.append(st)}
  const d=document.createElement('div'); d.className='appdl notranslate'; d.setAttribute('translate','no');
  d.innerHTML=`<div class="ai">🏜️</div><div><h3>${t[0]}<small>${E[0]}</small></h3><p>${t[1]}</p><p class="en">${E[1]}</p></div>
   <a class="abtn" href="${APK}" download>⬇️ ${t[2]} · ${E[2]}</a>
   <ol>${t[3].map((x,i)=>`<li>${x} <span>· ${E[3][i]}</span></li>`).join('')}</ol>`;
  grid.insertAdjacentElement('afterend',d);
}
window.addEventListener('load',appCard);

/* ---------- 🔍 site-wide search (top bar) ---------- */
function topSearch(){
  const inp=$('#topq'), box=$('#topres'); if(!inp) return;
  micify(inp,true);
  const norm=x=>String(x||'').toLowerCase().replace(/[​-‍]/g,'').replace(/[.,;:!?()"'’“”·—–-]/g,' ').replace(/\s+/g,' ').trim();
  const TY={c:['⚔','முரண்பாடு','Contradiction'],g:['📚','நற்செய்தி','Gospel'],p:['📄','பிரசுரம்','Pamphlet'],b:['🔞','ஆபாசங்கள்','Aabaasam']};
  let ready=false, loading=false, sel=-1, hits=[];
  const load=cb=>{ if(ready) return cb&&cb(); if(loading) return; loading=true;
    const sc=document.createElement('script'); sc.src='data/sindex.js?v='+((window.HUB&&HUB.v)||Math.floor(Date.now()/36e5));
    sc.onload=()=>{ready=true; (window.SINDEX||[]).forEach(e=>{e._n=norm(e[1]+' '+e[2]+' '+e[4]); e._t=norm(e[1]+' '+e[2])}); cb&&cb()};
    sc.onerror=()=>{loading=false;toast('Search needs an internet connection')}; document.head.append(sc)};
  const lang=()=>store.get('blang','te');
  function run(){
    const q=inp.value, w=norm(q).split(' ').filter(Boolean);
    if(!w.length){box.classList.remove('on');box.innerHTML='';return}
    if(!ready){load(run);box.innerHTML='<div class="trow muted">⏳ …</div>';box.classList.add('on');return}
    const all=(window.SINDEX||[]).filter(e=>w.every(x=>e._n.includes(x)));
    all.forEach(e=>e._s=w.filter(x=>e._t.includes(x)).length);
    all.sort((a,b)=>b._s-a._s);
    hits=[]; const per={c:6,g:3,p:4,b:3};
    ['c','g','p','b'].forEach(t=>hits.push(...all.filter(e=>e[0]===t).slice(0,per[t])));
    const nc=all.filter(e=>e[0]==='c').length, L=lang(), qq=encodeURIComponent(q.trim());
    const ttl=e=>L==='en'?esc(e[2]||e[1]):`<span class="tef">${esc(e[1]||e[2])}</span>${e[2]&&e[1]?`<small>${esc(e[2])}</small>`:''}`;
    box.innerHTML=(hits.length?hits.map((e,i)=>`<a class="trow ${i===sel?'sel':''}" href="${e[3]}"><span class="ti">${TY[e[0]][0]}</span><span class="tt">${ttl(e)}</span><span class="tk">${L==='en'?TY[e[0]][2]:TY[e[0]][1]}</span></a>`).join(''):`<div class="trow muted">${L==='en'?'Nothing found — try another word':'எதுவும் கிடைக்கவில்லை — வேறு சொல்லை முயலுங்கள்'}</div>`)
      +`<div class="tfoot">${nc?`<a href="contradictions.html#q=${qq}">⚔ ${L==='en'?`All ${nc} contradiction results`:`அனைத்து ${nc} முரண்பாட்டு முடிவுகள்`} →</a>`:''}<a href="index.html#q=${qq}">📚 ${L==='en'?'Search inside the gospel texts':'நற்செய்தி வசனங்களில் தேடுங்கள்'} →</a></div>`;
    box.classList.add('on');
  }
  let t; inp.addEventListener('input',()=>{sel=-1;clearTimeout(t);t=setTimeout(run,180)});
  inp.addEventListener('focus',()=>{load();if(inp.value.trim())run()});
  inp.addEventListener('keydown',e=>{
    const rows=[...box.querySelectorAll('a.trow')];
    if(e.key==='ArrowDown'||e.key==='ArrowUp'){e.preventDefault(); if(!rows.length)return; sel=(sel+(e.key==='ArrowDown'?1:-1)+rows.length)%rows.length; rows.forEach((r,i)=>r.classList.toggle('sel',i===sel)); rows[sel].scrollIntoView({block:'nearest'})}
    if(e.key==='Enter'){e.preventDefault(); const r=rows[sel>=0?sel:0]; if(r) location.href=r.href; else if(inp.value.trim()) location.href='contradictions.html#q='+encodeURIComponent(inp.value.trim())}
    if(e.key==='Escape'){box.classList.remove('on');inp.blur()}
  });
  document.addEventListener('click',e=>{if(!e.target.closest('.gs')) box.classList.remove('on')});
  box.addEventListener('click',e=>{const a=e.target.closest('a'); if(a){box.classList.remove('on'); if(a.getAttribute('href').split('#')[0]===location.pathname.split('/').pop()) setTimeout(()=>dispatchEvent(new HashChangeEvent('hashchange')),0)}});
}
