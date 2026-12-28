import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/pdf_buttons.dart';
import '../widgets/share.dart';
import '../widgets/ui.dart';

class PamphletList extends StatelessWidget {
  const PamphletList({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<Map<String, dynamic>>(future: Repo.pamphlets(lang), builder: (c, data) {
      final pnt = Map<String, dynamic>.from(data['PNT']);
      final all = {for (final p in List<Map<String, dynamic>>.from(data['PAMPHLETS'])) p['id']: p};
      final cats = List<Map<String, dynamic>>.from(data['PCATS']);
      final total = all.length + 1;
      return DCPage(
        eyebrow: '${S.en('pamphlets')} · $total', title: S.r(lang, 'pamphlets'), titleEn: S.en('pamphlets'), accent: d.sapphire,
        slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
          EntryCard(color: dataColor(c, '#b08a3a'), icon: Icons.menu_book_rounded, r: pnt['title_te'], en: pnt['title_en'], meta: pick(pnt['kicker_te'], pnt['kicker_en']),
              sub: pnt['intro_te'], subEn: pnt['intro_en'], onTap: () => push(c, PntReader(pnt: pnt))),
          for (final cat in cats) ...[
            SectionHead('${cat['icon'] ?? ''}  ${pick(cat['te'], cat['en'])}'),
            for (final id in List<String>.from(cat['topics'] ?? const []))
              if (all[id] != null) EntryCard(
                color: dataColor(c, all[id]!['color']), lead: '${all[id]!['num']}', r: all[id]!['title_te'], en: all[id]!['title_en'],
                sub: all[id]!['subtitle_te'], subEn: all[id]!['subtitle_en'], meta: '${(all[id]!['points'] as List).length} ${S.en('questions')}',
                onTap: () => push(c, PamphletReader(p: all[id]!)),
              ),
          ],
        ]))],
      );
    });
  }
}

/// Verse groups as stored by the site: {en:[{ref,v:[[n,text]]}], te:[...]}.
class VerseGroups extends StatelessWidget {
  final Map<String, dynamic>? verses;
  const VerseGroups({super.key, required this.verses});
  @override
  Widget build(BuildContext context) {
    final v = verses; if (v == null) return const SizedBox.shrink();
    final en = List<Map<String, dynamic>>.from(v['en'] ?? const []);
    final te = List<Map<String, dynamic>>.from(v['te'] ?? const []);
    String join(Map<String, dynamic>? g) => g == null ? '' : List.from(g['v'] ?? const []).map((x) => '${x[0]} ${x[1]}').join('  ');
    final n = en.length > te.length ? en.length : te.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < n; i++) ...[
        const SizedBox(height: 10),
        VerseBlock(
          label: S.ui == 'en' ? (i < en.length ? en[i]['ref'] : null)
              : [if (i < te.length) te[i]['ref'], if (S.alsoEnglish && i < en.length && (i >= te.length || en[i]['ref'] != te[i]['ref'])) en[i]['ref']].whereType<String>().join('  ·  '),
          r: i < te.length ? join(te[i]) : null, en: i < en.length ? join(en[i]) : null,
        ),
      ],
    ]);
  }
}

class PamphletReader extends StatelessWidget {
  final Map<String, dynamic> p;
  const PamphletReader({super.key, required this.p});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final col = dataColor(context, p['color']);
    final pts = List<Map<String, dynamic>>.from(p['points'] ?? const []);
    final key = p['key'] as Map?;
    return DCPage(
      eyebrow: '${S.en('pamphlets')} · ${p['num']}', accent: col, title: p['title_te'], titleEn: p['title_en'], sub: p['subtitle_te'], subEn: p['subtitle_en'],
      slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
        GlassCard(child: Bi(r: p['intro_te'], en: p['intro_en'], gap: 10, style: (r) => T.body(context, regional: r, lang: lang, size: 15.5))),
        const SizedBox(height: 12),
        PamphletPdfButtons(lang: lang, id: '${p['id']}', title: pick(p['title_te'], p['title_en'])),
        if (key != null) ...[
          const SizedBox(height: 14),
          VerseBlock(label: _keyLabel(key),
              r: List.from(key['te']?['v'] ?? const []).map((x) => '${x[0]} ${x[1]}').join('  '),
              en: List.from(key['en']?['v'] ?? const []).map((x) => '${x[0]} ${x[1]}').join('  ')),
        ],
        SectionHead('${pts.length} ${S.en('questions')}', color: col),
        for (var i = 0; i < pts.length; i++) Padding(padding: const EdgeInsets.only(bottom: 14), child: GlassCard(tint: col, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 32, height: 32, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: d.surface, border: Border.all(color: col.withValues(alpha: .55))),
                child: Text('${i + 1}', style: T.label(context, lang: lang, size: 14, color: col, w: 750))),
            const SizedBox(width: 12),
            Expanded(child: Bi(r: pts[i]['head_te'], en: pts[i]['head_en'], gap: 2, style: (r) => T.title(context, regional: r, lang: lang, size: 18.5))),
          ]),
          const SizedBox(height: 10),
          Bi(r: pts[i]['q_te'], en: pts[i]['q_en'], gap: 8, style: (r) => T.body(context, regional: r, lang: lang, size: 15)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final r in List<String>.from(pts[i]['refs'] ?? const [])) RefChip(r)]),
          VerseGroups(verses: pts[i]['verses'] == null ? null : Map<String, dynamic>.from(pts[i]['verses'])),
          const SizedBox(height: 6),
          ShareRow(color: col, subject: pick(pts[i]['head_te'], pts[i]['head_en']), text: () => [
            '${i + 1}. ${pick(pts[i]['head_te'], pts[i]['head_en'])}', '',
            pick(pts[i]['q_te'], pts[i]['q_en']), '',
            List<String>.from(pts[i]['refs'] ?? const []).join(' · '), '',
            '${pick(p['title_te'], p['title_en'])} — ${siteLink(lang)}pamphlet_${p['id']}.html',
          ].join('\n')),
        ]))),
        if ('${p['think_te']}${p['think_en']}'.trim().isNotEmpty) GlassCard(tint: d.gold, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.lightbulb_outline_rounded, color: d.gold), const SizedBox(width: 12),
          Expanded(child: Bi(r: p['think_te'], en: p['think_en'], gap: 8, style: (r) => T.title(context, regional: r, lang: lang, size: 17.5))),
        ])),
      ]))],
    );
  }
}

/// The original "Bible Verses" pamphlet: sections A/B/C, each verse with its meaning.
class PntReader extends StatelessWidget {
  final Map<String, dynamic> pnt;
  const PntReader({super.key, required this.pnt});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final secs = Map<String, dynamic>.from(pnt['sections'] ?? const {});
    final entries = List<Map<String, dynamic>>.from(pnt['entries'] ?? const []);
    final cols = {'A': d.sapphire, 'B': d.ruby, 'C': d.amber};
    var n = 0;
    return DCPage(
      eyebrow: '${pick(pnt['kicker_te'], pnt['kicker_en'])} · ${entries.length}', title: pnt['title_te'], titleEn: pnt['title_en'], sub: pnt['intro_te'], subEn: pnt['intro_en'], accent: d.gold,
      slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
        PamphletPdfButtons(lang: lang, id: 'nt_original', title: pick(pnt['title_te'], pnt['title_en'])),
        const SizedBox(height: 8),
        for (final s in secs.keys) ...[
          SectionHead(pick(secs[s]['te'], secs[s]['en']), color: cols[s]),
          for (final e in entries.where((e) => e['sec'] == s)) Padding(padding: const EdgeInsets.only(bottom: 14), child: GlassCard(tint: cols[s], child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${++n}', style: T.label(context, lang: lang, size: 13, color: cols[s], w: 750)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final r in List<String>.from(e['refs'] ?? const [])) RefChip(r)]),
            VerseGroups(verses: e['verses'] == null ? null : Map<String, dynamic>.from(e['verses'])),
            const SizedBox(height: 12),
            Bi(r: e['meaning_te'], en: e['meaning_en'], gap: 8, style: (r) => T.body(context, regional: r, lang: lang, size: 15)),
          ]))),
        ],
        GlassCard(tint: d.gold, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Bi(r: pnt['closing_title_te'], en: pnt['closing_title_en'], style: (r) => T.title(context, regional: r, lang: lang, size: 22)),
          const SizedBox(height: 8),
          Bi(r: pnt['closing_te'], en: pnt['closing_en'], gap: 8, style: (r) => T.body(context, regional: r, lang: lang, size: 15)),
        ])),
      ]))],
    );
  }
}

String _keyLabel(Map key) {
  final te = (key['te'] as Map?)?['ref'] as String?, en = (key['en'] as Map?)?['ref'] as String?;
  if (S.ui == 'en') return en ?? te ?? '';
  return {?te, if (S.alsoEnglish) ?en}.join('  ·  ');
}
