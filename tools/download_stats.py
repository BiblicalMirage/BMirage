#!/usr/bin/env python3
"""App download log, kept on the `stats` branch.

GitHub counts downloads of each release file but forgets them when the old release is
deleted (the Android workflow keeps only the 3 newest). This script, given the releases
JSON from the GitHub API and the stats folder, keeps the highest count ever seen for every
file (so deleted releases still count), a daily history, and a readable summary:

    counts.json     every release file ever seen: downloads, published date, last checked
    downloads.csv   date,release,file,downloads (one row per file per day; same day is replaced)
    README.md       totals, per-release table, downloads per day

Only totals: GitHub gives no names, places or devices, and none are collected.

    python3 tools/download_stats.py releases.json stats_dir
"""
import csv
import datetime
import io
import json
import os
import sys


def kind(name):
    return 'iPhone' if name.endswith('.ipa') else 'Android' if name.endswith('.apk') else 'other'


def main():
    rel_file, out = sys.argv[1], sys.argv[2]
    today = datetime.datetime.now(datetime.timezone.utc).date().isoformat()
    releases = [r for r in json.load(open(rel_file)) if r['tag_name'].startswith('app-v')]

    cp = os.path.join(out, 'counts.json')
    counts = json.load(open(cp)) if os.path.exists(cp) else {}
    for r in releases:
        for a in r['assets']:
            k = f"{r['tag_name']}/{a['name']}"
            c = counts.setdefault(k, {'downloads': 0})
            c['downloads'] = max(c['downloads'], a['download_count'])
            c['published'] = r['published_at'][:10]
            c['last_checked'] = today
    json.dump(counts, open(cp, 'w'), indent=1, sort_keys=True)

    # Daily history: replace today's rows, keep earlier days.
    hp = os.path.join(out, 'downloads.csv')
    rows = list(csv.reader(open(hp))) [1:] if os.path.exists(hp) else []
    rows = [x for x in rows if x and x[0] != today]
    for r in releases:
        for a in r['assets']:
            rows.append([today, r['tag_name'], a['name'], str(a['download_count'])])
    buf = io.StringIO()
    w = csv.writer(buf, lineterminator='\n')
    w.writerow(['date', 'release', 'file', 'downloads'])
    w.writerows(sorted(rows, key=lambda x: (x[0], int(x[1][6:]) if x[1][6:].isdigit() else 0, x[2])))
    open(hp, 'w').write(buf.getvalue())

    # Summary.
    tot = {'Android': 0, 'iPhone': 0}
    for k, c in counts.items():
        t = kind(k)
        if t in tot:
            tot[t] += c['downloads']
    # Downloads per day = growth of the all-time total between days (from the history).
    by_day = {}
    best = {}
    for d, tag, name, n in sorted(rows, key=lambda x: x[0]):
        best[(tag, name)] = max(best.get((tag, name), 0), int(n))
        by_day[d] = dict(best)
    days = sorted(by_day)
    lines = ['# Biblical Mirage app downloads', '',
             f'Last checked: {today} (UTC). Counts every download of the release files, including',
             'updates installed from inside the app, so it is downloads, not unique people.',
             'GitHub gives only totals: no names, places or devices.', '',
             f'**All time: {tot["Android"]} Android (APK) · {tot["iPhone"]} iPhone (.ipa)**', '',
             '## Per release', '', '| Release | Published | File | Downloads |', '|---|---|---|---|']
    for k in sorted(counts, key=lambda k: (-int(k.split('/')[0][6:] or 0), k)):
        tag, name = k.split('/', 1)
        lines.append(f'| {tag} | {counts[k]["published"]} | {name} | {counts[k]["downloads"]} |')
    lines += ['', '## Downloads per day (all files)', '', '| Day | New downloads | Running total |', '|---|---|---|']
    for d in days[-60:][::-1]:
        total = sum(by_day[d].values())
        i = days.index(d)
        before = sum(by_day[days[i - 1]].values()) if i else None
        lines.append(f'| {d} | {"—" if before is None else total - before} | {total} |')
    lines += ['', 'Daily history: downloads.csv. Every file ever released: counts.json.',
              'Day 1 counts everything downloaded before the log started.']
    open(os.path.join(out, 'README.md'), 'w').write('\n'.join(lines) + '\n')
    print(f'Android {tot["Android"]}, iPhone {tot["iPhone"]}, files {len(counts)}')


if __name__ == '__main__':
    main()
