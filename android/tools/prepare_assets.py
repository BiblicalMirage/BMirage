#!/usr/bin/env python3
"""Copy the website (docs/) into the app's assets/www, leaving out the big downloads
(PDFs, zips — the app fetches those from the live site), and add the desert theme.
usage: prepare_assets.py <docs_dir> <out_www_dir>"""
import os, shutil, sys
docs, out = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKIP_EXT = {'.pdf', '.zip', '.sample', '.rtf', '.rtfd', '.md', '.ds_store'}
SKIP_NAMES = {'.DS_Store', '.nojekyll', 'CNAME'}
if os.path.exists(out): shutil.rmtree(out)
n = size = 0
for root, dirs, files in os.walk(docs):
    dirs[:] = [d for d in dirs if not d.startswith('.') and not d.endswith('.rtfd')]
    rel = os.path.relpath(root, docs)
    for f in files:
        if f in SKIP_NAMES or os.path.splitext(f)[1].lower() in SKIP_EXT: continue
        dst = os.path.join(out, rel, f)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(os.path.join(root, f), dst)
        n += 1; size += os.path.getsize(dst)
css = open(os.path.join(HERE, 'desert', 'desert.css'), encoding='utf-8').read()
js = open(os.path.join(HERE, 'desert', 'desert.js'), encoding='utf-8').read()
themed = 0
for root, _, files in os.walk(out):
    if 'site.css' in files and 'site.js' in files:
        with open(os.path.join(root, 'site.css'), 'a', encoding='utf-8') as fh: fh.write('\n' + css)
        with open(os.path.join(root, 'site.js'), 'a', encoding='utf-8') as fh: fh.write('\n;' + js)
        themed += 1
print(f'{n} files, {size/1e6:.1f} MB copied; Desert Cult theme added to {themed} language folders')
