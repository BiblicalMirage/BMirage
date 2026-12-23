import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/pdf_buttons.dart';
import '../widgets/ui.dart';
import 'search.dart';

/// Explicit passages. The section name differs per language (never "Boothulu" outside Telugu).
class BoothuluList extends StatelessWidget {
  const BoothuluList({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<List>(future: Repo.boothulu(lang), builder: (c, secs) {
      final n = secs.fold<int>(0, (a, s) => a + (s['items'] as List).length);
      return DCPage(
        eyebrow: '${S.en('boothulu')} · $n', title: S.r(lang, 'boothulu'), titleEn: S.en('boothulu'), accent: d.amber, actions: const [SearchButton()],
        slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
          GlassCard(tint: d.amber, padding: const EdgeInsets.all(14), child: Row(children: [
            Icon(Icons.warning_amber_rounded, color: d.amber), const SizedBox(width: 12),
            Expanded(child: Text('18+ · ${S.r(lang, 'checkBible')}', style: T.body(c, regional: true, lang: lang, size: 14))),
          ])),
          const SizedBox(height: 14),
          SectionPdfButtons(lang: lang, dir: 'boothulu', id: 'all', title: S.r(lang, 'boothulu')),
          const SizedBox(height: 16),
          for (var i = 0; i < secs.length; i++)
            EntryCard(color: d.amber, lead: '${i + 1}', r: secs[i]['title_te'], en: secs[i]['title_en'], sub: secs[i]['intro_te'], subEn: secs[i]['intro_en'],
                meta: '${(secs[i]['items'] as List).length} ${S.en('passages')}',
                onTap: () => push(c, BoothuluSection(sec: Map<String, dynamic>.from(secs[i])))),
        ]))],
      );
    });
  }
}

class BoothuluSection extends StatelessWidget {
  final Map<String, dynamic> sec;
  const BoothuluSection({super.key, required this.sec});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    final items = List<Map<String, dynamic>>.from(sec['items']);
    return DCPage(
      eyebrow: '${S.en('boothulu')} · ${items.length}', accent: d.amber, title: sec['title_te'], titleEn: sec['title_en'], sub: sec['intro_te'], subEn: sec['intro_en'],
      slivers: [
        if (sec['id'] != null) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: SectionPdfButtons(lang: lang, dir: 'boothulu', id: '${sec['id']}', title: '${sec['title_te']}'))),
        SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.builder(
        itemCount: items.length,
        itemBuilder: (c, i) => EntryCard(color: d.amber, lead: '${i + 1}', meta: pick(items[i]['label_te'], items[i]['label_en']),
            r: items[i]['head_te'], en: items[i]['head_en'], onTap: () => push(c, BoothuluItem(it: items[i]))),
      ))],
    );
  }
}

class BoothuluItem extends StatelessWidget {
  final Map<String, dynamic> it;
  const BoothuluItem({super.key, required this.it});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final kjv = List.from(it['kjv'] ?? const []).map((x) => '${x[0]} ${x[1]}').join('  ');
    return DCPage(
      eyebrow: pick(it['label_te'], it['label_en']), accent: d.amber, title: it['head_te'], titleEn: it['head_en'],
      slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
        Wrap(spacing: 8, runSpacing: 8, children: [for (final r in List<String>.from(it['refs'] ?? const [])) RefChip(r)]),
        if ('${it['context_te']}${it['context_en']}'.trim().isNotEmpty) ...[
          SectionHead(S.en('context')),
          Bi(r: it['context_te'], en: it['context_en'], gap: 8, style: (r) => T.body(context, regional: r, lang: lang, size: 15.5)),
        ],
        SectionHead(lang == 'te' ? '${S.en('oldBible')} · 1881' : S.en('oldBible'), color: d.amber),
        VerseBlock(label: pick(it['label_te'], it['label_en']), r: it['te_1881'], en: kjv.isEmpty ? null : kjv),
        if ((it['notes_1881'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 8), Text('${it['notes_1881']}', style: T.body(context, regional: true, lang: lang, size: 13.5, color: d.muted)),
        ],
        if ((it['modern_te'] ?? '').toString().isNotEmpty && AppScope.of(context).showRegional) ...[
          SectionHead(S.en('modernBible'), color: d.teal),
          VerseBlock(r: it['modern_te']),
        ],
        if ('${it['modern_diff_te']}${it['modern_diff_en']}'.trim().isNotEmpty) ...[
          SectionHead(S.en('whatChanged'), color: d.teal),
          GlassCard(tint: d.teal, child: Bi(r: it['modern_diff_te'], en: it['modern_diff_en'], gap: 8, style: (r) => T.body(context, regional: r, lang: lang, size: 14.5))),
        ],
        if ('${it['q_te']}${it['q_en']}'.trim().isNotEmpty) ...[
          SectionHead(S.en('question'), color: d.amber),
          GlassCard(tint: d.amber, child: Bi(r: it['q_te'], en: it['q_en'], gap: 10, style: (r) => T.title(context, regional: r, lang: lang, size: 18))),
        ],
      ]))],
    );
  }
}
