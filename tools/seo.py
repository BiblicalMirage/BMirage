#!/usr/bin/env python3
"""Search-engine tags and sitemap for the Biblical Mirage site (docs/).

The pages come from several generators (build_site, build_lang, pamphlets, family,
boothulu, contra), so instead of changing each one this script runs over the built
site: it puts one block of tags before </head> in every page (canonical URL, the
same page in the other languages for Google, description, link-preview card, icon)
and writes docs/sitemap.xml. Safe to run again: the block is replaced, not added.
The "SEO tags" GitHub workflow runs it after every push that changes docs/.

    python3 tools/seo.py [docs_dir]
"""
import html
import os
import re
import sys

BASE = 'https://biblicalmirage.github.io/BMirage/'
# folder -> Google language code. The root site is Telugu with English.
LANGS = [('', 'te'), ('kn/', 'kn'), ('hi/', 'hi'), ('ta/', 'ta')]
LOCALE = {'te': 'te_IN', 'kn': 'kn_IN', 'hi': 'hi_IN', 'ta': 'ta_IN'}
LANG_NAME = {'te': 'Telugu', 'kn': 'Kannada', 'hi': 'Hindi', 'ta': 'Tamil'}
# Pages whose generator writes no description.
FALLBACK_DESC = {
    'judas.html': 'The Gospel of Judas, verse by verse, with Bible parallels — English and {lang}. '
                  'The Coptic text found in Egypt, in which Jesus speaks with Judas Iscariot.',
}
# Google Search Console ownership (HTML tag method), on the home page.
# One tag per Google account that owns the property; keep old ones or that owner loses access.
GOOGLE_VERIFY = ['Js2lvD5kLslPGzHduVRXY605Ti-RPPlAeLnSUVwLwrc',
                 'Wbxiu-aFRDztWw3Z6HRunf3Y7bfogLYs-a9f8ASfQRs']
START, END = '<!--seo-->', '<!--/seo-->'
BLOCK_RE = re.compile(re.escape(START) + r'.*?' + re.escape(END) + r'\n?', re.S)


def url(folder, name):
    return BASE + folder + ('' if name == 'index.html' else name)


def tags(folder, code, name, title, desc, pages_in):
    out = [START,
           f'<link rel="canonical" href="{url(folder, name)}">']
    if folder == '' and name == 'index.html':
        out += [f'<meta name="google-site-verification" content="{v}">' for v in GOOGLE_VERIFY]
    for f, c in LANGS:
        if name in pages_in[f]:
            out.append(f'<link rel="alternate" hreflang="{c}" href="{url(f, name)}">')
    out.append(f'<link rel="alternate" hreflang="x-default" href="{url("", name)}">')
    if desc is not None:
        out.append(f'<meta name="description" content="{html.escape(desc)}">')
    out += [
        '<meta name="robots" content="index, follow, max-image-preview:large">',
        '<link rel="icon" type="image/png" href="' + BASE + 'img/favicon.png">',
        '<link rel="apple-touch-icon" href="' + BASE + 'img/apple-touch-icon.png">',
        '<meta property="og:site_name" content="Biblical Mirage">',
        f'<meta property="og:type" content="{"website" if name == "index.html" else "article"}">',
        f'<meta property="og:title" content="{title}">',
        f'<meta property="og:url" content="{url(folder, name)}">',
        f'<meta property="og:locale" content="{LOCALE[code]}">',
        f'<meta property="og:image" content="{BASE}img/icon.jpg">',
        '<meta name="twitter:card" content="summary">',
    ]
    d = desc
    if d is None:
        m = re.search(r'<meta name="description" content="([^"]*)"', pages_in[folder][name])
        d = html.unescape(m.group(1)) if m else ''
    if d:
        out.append(f'<meta property="og:description" content="{html.escape(d)}">')
    out.append(END)
    return '\n'.join(out) + '\n'


def main():
    docs = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), '..', 'docs')
    pages_in = {}
    for folder, _ in LANGS:
        d = os.path.join(docs, folder)
        pages_in[folder] = {n: open(os.path.join(d, n), encoding='utf-8').read()
                            for n in sorted(os.listdir(d)) if n.endswith('.html') and not n.startswith('google')}
    changed = 0
    for folder, code in LANGS:
        for name, src in pages_in[folder].items():
            body = BLOCK_RE.sub('', src)
            m = re.search(r'<title>(.*?)</title>', body, re.S)
            title = m.group(1).strip() if m else 'Biblical Mirage'
            desc = None  # keep the generator's own description
            if not re.search(r'<meta name="description"', body):
                desc = FALLBACK_DESC.get(name, '{t} — Biblical Mirage, in English and {lang}.').format(
                    t=html.unescape(title), lang=LANG_NAME[code])
            assert body.count('</head>') == 1, f'{folder}{name}: no single </head>'
            new = body.replace('</head>', tags(folder, code, name, title, desc, pages_in) + '</head>')
            if new != src:
                open(os.path.join(docs, folder, name), 'w', encoding='utf-8').write(new)
                changed += 1
    # Sitemap: every page, each with its language versions.
    lines = ['<?xml version="1.0" encoding="UTF-8"?>',
             '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">']
    for folder, _ in LANGS:
        for name in pages_in[folder]:
            lines.append(f'  <url><loc>{url(folder, name)}</loc>')
            for f, c in LANGS:
                if name in pages_in[f]:
                    lines.append(f'    <xhtml:link rel="alternate" hreflang="{c}" href="{url(f, name)}"/>')
            lines.append(f'    <xhtml:link rel="alternate" hreflang="x-default" href="{url("", name)}"/>')
            lines.append(f'    <priority>{"1.0" if name == "index.html" else "0.7"}</priority></url>')
    lines.append('</urlset>')
    sm = '\n'.join(lines) + '\n'
    p = os.path.join(docs, 'sitemap.xml')
    if not os.path.exists(p) or open(p, encoding='utf-8').read() != sm:
        open(p, 'w', encoding='utf-8').write(sm)
        changed += 1
    n = sum(len(v) for v in pages_in.values())
    print(f'{n} pages, {changed} files updated')


if __name__ == '__main__':
    main()
