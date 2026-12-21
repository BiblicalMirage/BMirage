// Convert the website's data/*.js files (window.X = {...}) into clean JSON for the Flutter app.
// usage: node export_data.mjs <docs_dir> <out_dir>
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';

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

for (const [lang, dir] of Object.entries(LANGS)) {
  const d = path.join(docs, dir, 'data');
  let total = 0;
  const w = load(['hub.js', 'catalog.js', 'contra.js', 'pamphlets.js', 'boothulu.js', 'family.js', 'sindex.js']
    .map(f => path.join(d, f)));
  total += write(lang, 'hub', w.HUB || {});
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
  total += write(lang, 'gospels', g.GDATA || {});
  console.log(`${lang}: ${(total / 1e6).toFixed(1)} MB  (window keys: ${Object.keys(w).join(', ')})`);
}
