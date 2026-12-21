import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';

class GospelList extends StatelessWidget {
  const GospelList({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final cols = [d.amethyst, d.sapphire, d.teal, d.emerald, d.amber, d.ruby];
    return Loader<List>(future: Repo.catalog(lang), builder: (c, cat) => DCPage(
      eyebrow: '${S.en('gospels')} · ${cat.length}', title: S.r(lang, 'gospels'), titleEn: S.en('gospels'), accent: d.amethyst,
      slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.builder(
        itemCount: cat.length,
        itemBuilder: (c, i) {
          final g = Map<String, dynamic>.from(cat[i]);
          return EntryCard(color: cols[i % cols.length], lead: '${i + 1}', r: g['te_title'], en: g['title'],
              meta: '${g['type']} · ${g['verses']} ${S.en('verses')}', sub: g['summary'], subLines: 3,
              onTap: () => push(c, GospelReader(slug: g['slug'], pdfs: Map<String, dynamic>.from(g['pdfs'] ?? const {}))));
        },
      ))],
    ));
  }
}

class GospelReader extends StatelessWidget {
  final String slug; final Map<String, dynamic> pdfs;
  const GospelReader({super.key, required this.slug, this.pdfs = const {}});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<Map<String, dynamic>>(future: Repo.gospels(lang), builder: (c, all) {
      final g = Map<String, dynamic>.from(all[slug] ?? const {});
      final meta = Map<String, dynamic>.from(g['meta'] ?? const {});
      final secs = List<Map<String, dynamic>>.from(g['sections'] ?? const []);
      String? pdf(String k) => pdfs[k] == null ? null : Uri.parse(siteBase(lang)).resolve(pdfs[k]).toString();
      final facts = [(S.en('date'), meta['date']), (S.en('textLang'), meta['language']), (S.en('manuscript'), meta['manuscript']), (S.en('found'), meta['discovered'])]
          .where((f) => (f.$2 ?? '').toString().isNotEmpty).toList();
      return DCPage(
        eyebrow: '${meta['type'] ?? ''} · ${secs.length} ${S.en('sections')}', accent: d.amethyst,
        title: g['te_title'] ?? g['title'], titleEn: g['title'], sub: meta['summary'],
        slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
          Wrap(spacing: 10, runSpacing: 10, children: [
            if (pdf('te') != null) GoldButton(text: '${S.r(lang, 'pdf')} · ${S.ui == 'en' ? S.englishName[lang] : S.native[lang]}', icon: Icons.download_rounded, onPressed: () => openUrl(pdf('te')!)),
            if (pdf('en') != null) LineButton(text: 'PDF · English', icon: Icons.download_rounded, onPressed: () => openUrl(pdf('en')!)),
          ]),
          if (S.ui != 'en' && pdf('te') != null) ...[
            const SizedBox(height: 14),
            GlassCard(tint: d.amethyst, padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline_rounded, color: d.amethyst), const SizedBox(width: 12),
              Expanded(child: Text(S.r(lang, 'gospelPdfNote'), style: T.body(c, regional: true, lang: lang, size: 14.5))),
            ])),
          ],
          const SizedBox(height: 18),
          GlassCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: Column(children: [
            for (final f in facts) Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 112, child: Text(hasIndic(f.$1) ? f.$1 : f.$1.toUpperCase(), style: hasIndic(f.$1) ? T.label(c, lang: lang, size: 13, color: d.gold, w: 650) : T.eyebrow(c, lang: lang, color: d.gold))),
              Expanded(child: Text('${f.$2}', style: T.body(c, regional: false, lang: lang, size: 14.5))),
            ])),
          ])),
          if ((meta['jesus'] ?? '').toString().isNotEmpty) ...[
            SectionHead(S.en('jesusInBook')),
            GlassCard(tint: d.amethyst, child: Text(meta['jesus'], style: T.body(c, regional: false, lang: lang, size: 15.5))),
          ],
          if (meta['themes'] is List && (meta['themes'] as List).isNotEmpty) ...[
            SectionHead(S.en('themes')),
            for (final t in meta['themes']) _Bullet(text: '$t', color: d.teal),
          ],
          if (meta['history'] is List && (meta['history'] as List).isNotEmpty) ...[
            SectionHead(S.en('history')),
            for (final t in meta['history']) _Bullet(text: '$t', color: d.amber),
          ],
          SectionHead('${S.en('sections')} · ${secs.length}'),
          for (var i = 0; i < secs.length; i++)
            EntryCard(color: d.amethyst, lead: '${secs[i]['num'] ?? i + 1}', r: secs[i]['title'], sub: secs[i]['intro'],
                meta: '${(secs[i]['verses'] as List?)?.length ?? 0} ${S.en('verses')}',
                onTap: () => push(c, SectionReader(title: g['te_title'] ?? g['title'], secs: secs, index: i))),
          if (g['translation'] != null) ...[
            const SizedBox(height: 8),
            Text('${g['translation']}', style: T.body(c, regional: false, lang: lang, size: 13, color: d.muted)),
          ],
        ]))],
      );
    });
  }
}

class _Bullet extends StatelessWidget {
  final String text; final Color color;
  const _Bullet({required this.text, required this.color});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!;
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 8), child: Transform.rotate(angle: .785, child: Container(width: 7, height: 7, color: color))),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: T.body(context, regional: false, lang: lang, size: 15))),
    ]));
  }
}

/// One section of a hidden gospel, verse by verse, with previous / next.
class SectionReader extends StatefulWidget {
  final String title; final List<Map<String, dynamic>> secs; final int index;
  const SectionReader({super.key, required this.title, required this.secs, required this.index});
  @override
  State<SectionReader> createState() => _SectionReaderState();
}

class _SectionReaderState extends State<SectionReader> {
  late int _i = widget.index;
  final _sc = ScrollController();

  void _go(int i) { setState(() => _i = i); if (_sc.hasClients) _sc.jumpTo(0); }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final s = widget.secs[_i];
    final verses = List<Map<String, dynamic>>.from(s['verses'] ?? const []);
    return DCPage(
      key: ValueKey(_i), controller: _sc,
      eyebrow: '${widget.title} · ${s['num'] ?? _i + 1}/${widget.secs.length}', accent: d.amethyst,
      title: s['title'], sub: s['intro'],
      slivers: [
        SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.builder(
          itemCount: verses.length,
          itemBuilder: (c, i) {
            final v = verses[i]; final par = List<String>.from(v['par'] ?? const []);
            return Padding(padding: const EdgeInsets.only(bottom: 18), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 44, child: Text('${v['n']}', style: T.label(c, lang: lang, size: (v['n'] ?? '').toString().length > 3 ? 10.5 : 14, color: d.gold, w: 700))),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${v['t']}', style: T.body(c, regional: false, lang: lang, size: 16.5)),
                if (par.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(S.en('parallels'), style: hasIndic(S.en('parallels')) ? T.label(c, lang: lang, size: 12.5, color: d.muted, w: 650) : T.eyebrow(c, lang: lang, color: d.muted)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 8, runSpacing: 8, children: [for (final p in par) RefChip(p)]),
                ],
                if ((v['note'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('${v['note']}', style: T.body(c, regional: false, lang: lang, size: 13.5, color: d.muted)),
                ],
              ])),
            ]));
          },
        )),
        SliverPadding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 0), sliver: SliverToBoxAdapter(child: Row(children: [
          if (_i > 0) Expanded(child: LineButton(text: '${widget.secs[_i - 1]['num'] ?? _i}', icon: Icons.arrow_back_rounded, onPressed: () => _go(_i - 1))),
          if (_i > 0 && _i < widget.secs.length - 1) const SizedBox(width: 12),
          if (_i < widget.secs.length - 1) Expanded(child: GoldButton(text: '${S.r(lang, 'continue')} · ${widget.secs[_i + 1]['num'] ?? _i + 2}',
              icon: Icons.arrow_forward_rounded, onPressed: () => _go(_i + 1))),
        ]))),
      ],
    );
  }
}
