// Convert the website's data/*.js files (window.X = {...}) into clean JSON for the Flutter app.
// usage: node export_data.mjs <docs_dir> <out_dir>
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

const I18N = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'i18n');

const [docs, out] = process.argv.slice(2);
const LANGS = { te: '', kn: 'kn', hi: 'hi', ta: 'ta' };
const GOSPELS = ['thomas', 'judas', 'mary', 'philip', 'peter', 'apoc_peter', 'john_secret', 'infancy_thomas',
  'protevangelion', 'nicodemus', 'pistis'];

function load(files) {
  const window = {};
  const ctx = vm.createContext({ window, Object, Array, JSON });
  for (const f of files) if (fs.existsSync(f)) vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: f });
  return window;
}
const write = (lang, name, obj) => {
  const p = path.join(out, lang, name + '.json');
  fs.mkdirSync(path.dirname(p), { recursive: true });
  fs.writeFileSync(p, JSON.stringify(obj));
  return fs.statSync(p).size;
};

const readJson = f => fs.existsSync(f) ? JSON.parse(fs.readFileSync(f, 'utf8')) : null;

// Add the regional gospel text (from i18n/gospels_<lang>.json) next to the English: *_r fields.
function withRegional(all, tr) {
  for (const [slug, g] of Object.entries(all)) {
    const t = tr[slug]; if (!t) continue;
    g.title_r = t.title; g.translation_r = t.translation; g.meta_r = { ...(t.meta || {}), summary: t.summary };
    for (const s of g.sections || []) {
      const ts = (t.sections || {})[s.id] || {};
      s.title_r = ts.title; s.intro_r = ts.intro;
      for (const v of s.verses || []) {
        const tv = (t.verses || {})[v.n] || {};
        v.t_r = tv.t; v.note_r = tv.note;
      }
    }
  }
  return all;
}

// Kinship words (anna, bava, mama…) from the website's family tree, so the app's "me" view uses exactly
// the same words. KW is a literal in assets/family.js; its gen:n=>`…${n}…` functions become "{n}" strings.
function kinshipWords() {
  const js = fs.readFileSync(path.join(docs, 'assets', 'family.js'), 'utf8');
  const lit = (name, end) => {
    const a = js.indexOf(`const ${name}={`); if (a < 0) throw new Error(`${name} not found in family.js`);
    const b = js.indexOf(end, a); return js.slice(a + `const ${name}=`.length, b + end.length - 1); // up to the closing brace
  };
  const kw = lit('KW', '\n};').replace(/gen:n=>`([^`]*)`/g, (_, t) => 'gen:' + JSON.stringify(t.replace('${n}', '{n}'))).replace(/gen:n=>''/g, "gen:''");
  const KW = vm.runInNewContext('(' + kw + ')');
  const UW = vm.runInNewContext('(' + lit('UW', '\n};') + ')');
  return { KW, UW };
}
const KIN = kinshipWords();

for (const [lang, dir] of Object.entries(LANGS)) {
  const d = path.join(docs, dir, 'data');
  write(lang, 'kinship', { w: KIN.KW[lang], en: KIN.KW.en,
    ui: Object.fromEntries(['focusW', 'noRel', 'tip'].map(k => [k, { r: KIN.UW[k]?.[lang] ?? '', en: KIN.UW[k]?.en ?? '' }])) });
  let total = 0;
  const w = load(['hub.js', 'catalog.js', 'contra.js', 'pamphlets.js', 'boothulu.js', 'family.js', 'sindex.js']
    .map(f => path.join(d, f)));
  // direct contradictions (two passages that cannot both be true) for the home card
  const direct = ((w.CONTRA || {}).items || []).filter(i => i.k === 'contradiction' && (i.sides || []).length === 2).length;
  total += write(lang, 'hub', { ...(w.HUB || {}), direct });
  const gtr = readJson(path.join(I18N, `gospels_${lang}.json`)) || {};
  for (const e of w.CATALOG || []) {
    const t = gtr[e.slug]; if (!t) continue;
    e.title_r = t.title; e.summary_r = t.summary; e.type_r = t.meta?.type;
  }
  total += write(lang, 'catalog', w.CATALOG || []);
  const contraKeys = Object.keys(w).filter(k => !['HUB', 'CATALOG', 'BOOTHULU', 'FAMILY', 'SINDEX'].includes(k) && !k.startsWith('P'));
  const contra = {}; for (const k of contraKeys) contra[k] = w[k];
  total += write(lang, 'contra', contra);
  const pam = {}; for (const k of Object.keys(w).filter(k => k.startsWith('P'))) pam[k] = w[k];
  total += write(lang, 'pamphlets', pam);
  total += write(lang, 'boothulu', w.BOOTHULU || []);
  total += write(lang, 'family', w.FAMILY || {});
  total += write(lang, 'search', w.SINDEX || []);
  // contradiction verse texts, one file per topic
  const cvDir = path.join(d, 'cv');
  if (fs.existsSync(cvDir)) {
    const cw = load(fs.readdirSync(cvDir).filter(f => f.endsWith('.js')).map(f => path.join(cvDir, f)));
    total += write(lang, 'verses', cw.CV || {});
  }
  const g = load(GOSPELS.map(s => path.join(d, s + '.js')));
  total += write(lang, 'gospels', withRegional(g.GDATA || {}, gtr));
  console.log(`${lang}: ${(total / 1e6).toFixed(1)} MB  (window keys: ${Object.keys(w).join(', ')})`);
}
