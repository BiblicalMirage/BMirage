"""Build i18n/gospels_<lang>.json: the regional text of the hidden gospels for the app.

usage: python3 tool/build_gospel_i18n.py <site_source_dir> <extra_dir>

Sources (read only):
  <site_source>/gdata/te/<slug>.json, <site_source>/lang_source/<kn|hi|ta>/gospels/<slug>.json
      verse text, section titles and intros, title, summary (the site's PDF translations)
  <extra_dir>/judas_te.json                  Telugu Judas (missing from gdata/te)
  <extra_dir>/meta_<lang>.json               fact panel, themes, history, translation line
  <extra_dir>/notes_<lang>.json              verse notes
  <extra_dir>/pistis_sections_<lang>.json    Pistis Sophia title, summary, section titles and intros
  <extra_dir>/pistis_v<K>_<lang>.json         Pistis Sophia verse text, in chunks
Output shape per slug: {title, summary, translation, meta, sections: {id: {title, intro}}, verses: {n: {t, note}}}
"""
import json
import os
import sys

src, extra = sys.argv[1:3]
out_dir = os.path.join(os.path.dirname(__file__), '..', 'i18n')
SLUGS = ['thomas', 'judas', 'mary', 'philip', 'peter', 'apoc_peter', 'john_secret', 'infancy_thomas',
         'protevangelion', 'nicodemus', 'pistis']


def load(p):
    return json.load(open(p, encoding='utf-8')) if os.path.exists(p) else None


def site(lang, slug):
    if lang == 'te':
        if slug == 'judas':
            return load(os.path.join(extra, 'judas_te.json'))
        parts = [load(os.path.join(src, 'gdata/te', f'{slug}.part{i}.json')) for i in (1, 2)]
        if parts[0]:
            a = parts[0]
            for b in parts[1:]:
                for k in ('sections', 'verses'):
                    a.setdefault(k, {}).update((b or {}).get(k, {}))
            return a
        return load(os.path.join(src, 'gdata/te', f'{slug}.json'))
    return load(os.path.join(src, 'lang_source', lang, 'gospels', f'{slug}.json'))


os.makedirs(out_dir, exist_ok=True)
for lang in ('te', 'kn', 'hi', 'ta'):
    meta = load(os.path.join(extra, f'meta_{lang}.json')) or {}
    notes = load(os.path.join(extra, f'notes_{lang}.json')) or {}
    pist = load(os.path.join(extra, f'pistis_sections_{lang}.json'))
    res = {}
    for slug in SLUGS:
        d = site(lang, slug) or (pist if slug == 'pistis' else None) or {}
        m = meta.get(slug, {})
        verses = {str(n): {'t': t} for n, t in (d.get('verses') or {}).items()}
        if slug == 'pistis':  # verse text in chunks: pistis_v<K>_<lang>.json = {n: text}
            for k in range(1, 20):
                for n, t in (load(os.path.join(extra, f'pistis_v{k}_{lang}.json')) or {}).items():
                    verses[str(n)] = {'t': t}
        for n, note in notes.get(slug, {}).items():
            verses.setdefault(str(n), {})['note'] = note
        res[slug] = {'title': d.get('title'), 'summary': d.get('summary'), 'translation': m.get('translation'),
                     'meta': m.get('meta', {}), 'sections': d.get('sections', {}), 'verses': verses}
    p = os.path.join(out_dir, f'gospels_{lang}.json')
    json.dump(res, open(p, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    print(lang, f'{os.path.getsize(p) / 1e6:.2f} MB', {s: len(v['verses']) for s, v in res.items()})
