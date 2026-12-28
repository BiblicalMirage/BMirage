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
import 'search.dart';
import 'simple_contra.dart' show cardText, quoteText;

/// Kinds of question, with words in each language.
class Kinds {
  static const order = ['contradiction', 'absurdity', 'science', 'history', 'morality', 'prophecy', 'other'];
  static const icons = {
    'contradiction': Icons.compare_arrows_rounded, 'absurdity': Icons.cyclone_rounded, 'science': Icons.science_outlined,
    'history': Icons.account_balance_outlined, 'morality': Icons.gavel_rounded, 'prophecy': Icons.visibility_outlined, 'other': Icons.help_outline_rounded,
  };
  static const en = {'contradiction': 'Contradiction', 'absurdity': 'Absurdity', 'science': 'Scientific error', 'history': 'Historical problem',
    'morality': 'Moral problem', 'prophecy': 'Failed prophecy', 'other': 'Other question'};
  static const _r = {
    'te': ['వైరుధ్యం', 'అసంబద్ధత', 'శాస్త్రీయ తప్పు', 'చారిత్రక సమస్య', 'నైతిక సమస్య', 'నెరవేరని ప్రవచనం', 'ఇతర ప్రశ్న'],
    'kn': ['ವಿರೋಧಾಭಾಸ', 'ಅಸಂಬದ್ಧತೆ', 'ವೈಜ್ಞಾನಿಕ ತಪ್ಪು', 'ಐತಿಹಾಸಿಕ ಸಮಸ್ಯೆ', 'ನೈತಿಕ ಸಮಸ್ಯೆ', 'ನೆರವೇರದ ಪ್ರವಾದನೆ', 'ಇತರ ಪ್ರಶ್ನೆ'],
    'hi': ['विरोधाभास', 'असंगति', 'वैज्ञानिक ग़लती', 'ऐतिहासिक समस्या', 'नैतिक समस्या', 'पूरी न हुई भविष्यवाणी', 'अन्य प्रश्न'],
    'ta': ['முரண்பாடு', 'அபத்தம்', 'அறிவியல் பிழை', 'வரலாற்றுச் சிக்கல்', 'நெறிச் சிக்கல்', 'நிறைவேறாத தீர்க்கதரிசனம்', 'பிற கேள்வி'],
  };
  static String r(String lang, String k) { if (S.ui == 'en') return en[k] ?? k; final i = order.indexOf(k); return i < 0 ? k : _r[lang]![i]; }
  static String label(String lang, String k) => S.alsoEnglish && S.ui != 'en' ? '${r(lang, k)} · ${en[k]}' : r(lang, k);
  static Color color(BuildContext c, String k) {
    final d = DC.of(c);
    return switch (k) { 'contradiction' => d.ruby, 'absurdity' => d.amethyst, 'science' => d.sapphire, 'history' => d.amber,
      'morality' => d.teal, 'prophecy' => d.emerald, _ => d.gold };
  }
}

// ───────────────────────── topics ─────────────────────────

class ContraTopics extends StatelessWidget {
  const ContraTopics({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<Map<String, dynamic>>(future: Repo.contra(lang), builder: (c, data) {
      final topics = List<Map<String, dynamic>>.from(data['topics']);
      final n = (data['items'] as List).length;
      return DCPage(
        eyebrow: '${S.en('contra')} · $n', title: S.r(lang, 'contra'), titleEn: S.en('contra'), sub: S.r(lang, 'checkBible'), actions: const [SearchButton()],
        slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.builder(
          itemCount: topics.length + 1,
          itemBuilder: (c, i) {
            if (i == 0) {
              return EntryCard(color: d.gold, icon: Icons.all_inclusive_rounded, r: S.r(lang, 'all'), en: S.en('all'), meta: '$n ${S.en('questions')}',
                  onTap: () => push(c, const ContraList()));
            }
            final t = topics[i - 1];
            return EntryCard(
              color: dataColor(c, t['color']), lead: '${t['icon'] ?? ''}', r: t['title_te'], en: t['title_en'],
              meta: '${t['n']} ${S.en('questions')}', sub: t['intro_te'], subEn: t['intro_en'],
              onTap: () => push(c, ContraList(topicId: t['id'])),
            );
          },
        ))],
      );
    });
  }
}

// ───────────────────────── list ─────────────────────────

class ContraList extends StatefulWidget {
  final String? topicId;
  const ContraList({super.key, this.topicId});
  @override
  State<ContraList> createState() => _ContraListState();
}

class _ContraListState extends State<ContraList> {
  String? _kind;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<Map<String, dynamic>>(future: Repo.contra(lang), builder: (c, data) {
      final topics = {for (final t in List<Map<String, dynamic>>.from(data['topics'])) t['id']: t};
      final topic = topics[widget.topicId];
      var items = List<Map<String, dynamic>>.from(data['items']).where((i) => widget.topicId == null || i['t'] == widget.topicId).toList();
      final kinds = Kinds.order.where((k) => items.any((i) => i['k'] == k)).toList();
      if (_kind != null) items = items.where((i) => i['k'] == _kind).toList();
      if (_q.trim().isNotEmpty) {
        final q = _q.trim().toLowerCase();
        items = items.where((i) => '${i['title_te']} ${i['title_en']} ${i['q_te']} ${i['q_en']} ${(i['sides'] as List).expand((s) => s['refs']).join(' ')}'.toLowerCase().contains(q)).toList();
      }
      final accent = topic != null ? dataColor(c, topic['color']) : d.gold;
      return DCPage(
        eyebrow: '${S.en('contra')} · ${items.length}', accent: accent,
        title: topic?['title_te'] ?? S.r(lang, 'contra'), titleEn: topic?['title_en'] ?? S.en('contra'), sub: topic?['intro_te'], subEn: topic?['intro_en'],
        slivers: [
          SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 14), child: SectionPdfButtons(
              lang: lang, dir: 'contradictions', id: widget.topicId ?? 'all', title: '${topic?['title_te'] ?? S.r(lang, 'contra')}'))),
          SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: TextField(
            onChanged: (v) => setState(() => _q = v),
            style: T.body(c, regional: true, lang: lang, size: 15),
            decoration: InputDecoration(hintText: S.r(lang, 'searchHint'), prefixIcon: Icon(Icons.search_rounded, color: d.muted)),
          ))),
          SliverToBoxAdapter(child: SizedBox(height: 46, child: ListView(
            scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              _KindChip(label: S.r(lang, 'all'), selected: _kind == null, color: d.gold, onTap: () => setState(() => _kind = null)),
              for (final k in kinds) _KindChip(label: Kinds.r(lang, k), icon: Kinds.icons[k], selected: _kind == k, color: Kinds.color(c, k),
                  onTap: () => setState(() => _kind = _kind == k ? null : k)),
            ],
          ))),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          if (items.isEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(32), child: Text(S.r(lang, 'noResults'), textAlign: TextAlign.center,
              style: T.body(c, regional: true, lang: lang, color: d.muted)))),
          SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.builder(
            itemCount: items.length,
            itemBuilder: (c, i) {
              final it = items[i]; final k = it['k'] as String;
              return EntryCard(color: Kinds.color(c, k), icon: Kinds.icons[k], meta: Kinds.label(lang, k),
                  r: it['title_te'], en: it['title_en'], sub: it['q_te'], subEn: it['q_en'], onTap: () => push(c, ContraDetail(item: it)));
            },
          )),
        ],
      );
    });
  }
}

class _KindChip extends StatelessWidget {
  final String label; final bool selected; final Color color; final VoidCallback onTap; final IconData? icon;
  const _KindChip({required this.label, required this.selected, required this.color, required this.onTap, this.icon});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    return Padding(padding: const EdgeInsets.only(right: 8), child: Material(
      color: selected ? color.withValues(alpha: .18) : d.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? color : d.line)),
      child: InkWell(customBorder: const StadiumBorder(), onTap: onTap, child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 16, color: color), const SizedBox(width: 6)],
          Text(label, style: T.label(context, lang: lang, size: 13.5, color: selected ? d.ink : d.muted, w: selected ? 700 : 520)),
        ]),
      )),
    ));
  }
}

// ───────────────────────── detail ─────────────────────────

class ContraDetail extends StatelessWidget {
  final Map<String, dynamic>? item; final String? id;
  const ContraDetail({super.key, required Map<String, dynamic> this.item}) : id = null;
  const ContraDetail.byId(String this.id, {super.key}) : item = null;

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!;
    return Loader<List<dynamic>>(
      future: Future.wait([Repo.contra(lang), Repo.verses(lang)]),
      builder: (c, r) {
        final data = r[0] as Map<String, dynamic>; final verses = r[1] as Map<String, dynamic>;
        final it = item ?? List<Map<String, dynamic>>.from(data['items']).firstWhere((x) => x['id'] == id, orElse: () => <String, dynamic>{});
        if (it.isEmpty) return DCPage(title: S.r(lang, 'noResults'), slivers: const []);
        return _Detail(it: it, verses: verses, topics: List<Map<String, dynamic>>.from(data['topics']));
      },
    );
  }
}

class _Detail extends StatelessWidget {
  final Map<String, dynamic> it, verses; final List<Map<String, dynamic>> topics;
  const _Detail({required this.it, required this.verses, required this.topics});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context); final lang = st.lang!; final d = DC.of(context);
    final k = it['k'] as String; final kc = Kinds.color(context, k);
    final sides = List<Map<String, dynamic>>.from(it['sides'] ?? const []);
    final topic = topics.where((t) => t['id'] == it['t']).firstOrNull;
    final id = 'c:${it['id']}';
    final marked = st.bookmarks.contains(id);
    final sideCols = [d.sapphire, d.ruby, d.amethyst, d.teal];
    return DCPage(
      eyebrow: topic == null ? null : pick(topic['title_te'], topic['title_en']), accent: kc,
      title: it['title_te'], titleEn: it['title_en'],
      actions: [
        IconButton(tooltip: S.r(lang, 'copy'), icon: Icon(Icons.copy_rounded, color: d.muted),
            onPressed: () => copyText(context, cardText(it, false, verses, lang))),
        IconButton(tooltip: S.r(lang, 'share'), icon: Icon(Icons.share_rounded, color: d.muted),
            onPressed: () => shareText(context, cardText(it, false, verses, lang), subject: pick(it['title_te'], it['title_en']))),
        IconButton(tooltip: 'Bookmark', onPressed: () => st.toggleMark(id),
            icon: Icon(marked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: marked ? d.gold : d.muted)),
      ],
      slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
        Wrap(spacing: 8, runSpacing: 8, children: [Badge2(Kinds.label(lang, k), color: kc, icon: Kinds.icons[k])]),
        const SizedBox(height: 18),
        for (var i = 0; i < sides.length; i++) ...[
          if (i > 0) _Versus(color: kc),
          _SideCard(side: sides[i], verses: verses, color: sideCols[i % sideCols.length],
              label: sides.length == 2 ? (i == 0 ? S.r(lang, 'sideA') : S.r(lang, 'sideB')) : '${i + 1}'),
        ],
        if ('${it['ex_te']}${it['ex_en']}'.trim().isNotEmpty) ...[
          SectionHead(S.en('explanation')),
          GlassCard(child: Bi(r: it['ex_te'], en: it['ex_en'], gap: 10, style: (r) => T.body(context, regional: r, lang: lang, size: 15.5))),
        ],
        if ('${it['q_te']}${it['q_en']}'.trim().isNotEmpty) ...[
          SectionHead(S.en('question'), color: kc),
          GlassCard(tint: kc, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.help_rounded, color: kc), const SizedBox(width: 12),
            Expanded(child: Bi(r: it['q_te'], en: it['q_en'], gap: 10, style: (r) => T.title(context, regional: r, lang: lang, size: 18.5))),
          ])),
        ],
        if ('${it['tr_te']}${it['tr_en']}'.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          Bi(r: it['tr_te'], en: it['tr_en'], style: (r) => T.body(context, regional: r, lang: lang, size: 13.5, color: d.muted)),
        ],
        const SizedBox(height: 14),
        ShareRow(text: () => cardText(it, false, verses, lang), subject: pick(it['title_te'], it['title_en'])),
        const SizedBox(height: 18),
        Text(S.r(lang, 'checkBible'), style: T.body(context, regional: true, lang: lang, size: 13.5, color: d.muted)),
      ]))],
    );
  }
}

class _Versus extends StatelessWidget {
  final Color color;
  const _Versus({required this.color});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    return Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(children: [
      Expanded(child: Divider(color: d.line)),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 12), width: 40, height: 40, alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: d.surface, border: Border.all(color: color.withValues(alpha: .6))),
        child: Text('VS', style: T.label(context, lang: 'te', size: 12, color: color, w: 800)),
      ),
      Expanded(child: Divider(color: d.line)),
    ]));
  }
}

class _SideCard extends StatelessWidget {
  final Map<String, dynamic> side, verses; final Color color; final String label;
  const _SideCard({required this.side, required this.verses, required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!;
    final refs = List<String>.from(side['refs'] ?? const []);
    return GlassCard(tint: color, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: T.label(context, lang: lang, size: 13, color: color, w: 700)),
      const SizedBox(height: 8),
      Bi(r: side['te'], en: side['en'], gap: 8, style: (r) => T.body(context, regional: r, lang: lang, size: 16, w: 500)),
      if (refs.isNotEmpty) ...[
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final r in refs) RefChip(r)]),
      ],
      for (final r in refs)
        if (verses[r] != null) ...[
          const SizedBox(height: 12),
          VerseBlock(label: r, r: '${verses[r]['te'] ?? ''}'.trim().isNotEmpty ? verses[r]['te'] : verses[r]['m'], en: verses[r]['en']),
          Align(alignment: Alignment.centerRight, child: ShareIcons(text: () => quoteText(r, lang, verses))),
        ],
    ]));
  }
}
