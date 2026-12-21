import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/downloads.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';

/// Relation words, taken from the website's family tree (each language its own words).
class Rel {
  static const violent = {'rape', 'attempt'};
  static const illicit = {'incest', 'adultery', 'rape', 'attempt', 'prostitute'};
  static const relWords = {
    'te': {'wife': "భార్య", 'concubine': "ఉపపత్ని", 'levirate': "భార్య (చనిపోయిన సోదరుని భార్య)", 'betrothed': "కాబోయే భార్య", 'incest': "వావివరుసలు తప్పిన లైంగిక సంబంధం", 'adultery': "అక్రమ సంబంధం", 'rape': "అత్యాచారం", 'attempt': "అత్యాచార ప్రయత్నం", 'prostitute': "వేశ్యతో సంబంధం"},
    'kn': {'wife': "ಹೆಂಡತಿ", 'concubine': "ಉಪಪತ್ನಿ", 'levirate': "ಹೆಂಡತಿ (ಸತ್ತ ಸಹೋದರನ ಹೆಂಡತಿ)", 'betrothed': "ನಿಶ್ಚಿತ ವಧು", 'incest': "ವರಸೆ ತಪ್ಪಿದ ಲೈಂಗಿಕ ಸಂಬಂಧ", 'adultery': "ಅಕ್ರಮ ಸಂಬಂಧ", 'rape': "ಅತ್ಯಾಚಾರ", 'attempt': "ಅತ್ಯಾಚಾರದ ಯತ್ನ", 'prostitute': "ವೇಶ್ಯೆಯೊಂದಿಗೆ ಸಂಬಂಧ"},
    'hi': {'wife': "पत्नी", 'concubine': "रखैल (उपपत्नी)", 'levirate': "पत्नी (मरे भाई की विधवा)", 'betrothed': "मंगेतर", 'incest': "परिवार में वर्जित यौन संबंध", 'adultery': "अवैध संबंध (व्यभिचार)", 'rape': "बलात्कार", 'attempt': "बलात्कार का प्रयास", 'prostitute': "वेश्या से संबंध"},
    'ta': {'wife': "மனைவி", 'concubine': "மறுமனையாட்டி", 'levirate': "மனைவி (இறந்த சகோதரனின் மனைவி)", 'betrothed': "நிச்சயிக்கப்பட்ட பெண்", 'incest': "முறைகேடான உறவு (நெருங்கிய உறவினருடன்)", 'adultery': "கள்ள உறவு (விபசாரம்)", 'rape': "பாலியல் வன்முறை", 'attempt': "பாலியல் வன்முறை முயற்சி", 'prostitute': "வேசியுடன் உறவு"},
    'en': {'wife': "wife", 'concubine': "concubine", 'levirate': "wife (dead brother's widow)", 'betrothed': "fiancée", 'incest': "incest (sex within the family)", 'adultery': "adultery / illicit affair", 'rape': "rape", 'attempt': "attempted rape / forced attempt", 'prostitute': "with a prostitute"},
  };
  static String r(String lang, String t) => relWords[S.ui == 'en' ? 'en' : lang]?[t] ?? t;
  static String label(String lang, String t) => S.alsoEnglish && S.ui != 'en' ? '${r(lang, t)} · ${en(t)}' : r(lang, t);
  static String en(String t) => relWords['en']?[t] ?? t;
}

String _n(Map? m, {bool en = false}) => m == null ? '' : '${en || S.ui == 'en' ? (m['en'] ?? m['n'] ?? '') : (m['n'] ?? m['en'] ?? '')}';

// ───────────────────────── list ─────────────────────────

class FamilyList extends StatelessWidget {
  const FamilyList({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<Map<String, dynamic>>(future: Repo.family(lang), builder: (c, fam) {
      final chs = List<Map<String, dynamic>>.from(fam['chapters'])..sort((a, b) => (a['order'] ?? 0).compareTo(b['order'] ?? 0));
      return DCPage(
        eyebrow: '${S.en('families')} · ${chs.length}', title: S.r(lang, 'families'), titleEn: S.en('families'), accent: d.emerald,
        slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.builder(
          itemCount: chs.length,
          itemBuilder: (c, i) {
            final ch = chs[i];
            final bad = (ch['rels'] as List).where((r) => Rel.violent.contains(r['t'])).length;
            return EntryCard(color: bad > 0 ? d.ruby : d.emerald, lead: '${ch['emoji'] ?? ''}', r: _n(ch['title']), en: _n(ch['title'], en: true),
                meta: '${ch['era']} · ${(ch['people'] as List).length} ${S.en('people')}${bad > 0 ? '  ·  ⚠ $bad' : ''}',
                sub: _n(ch['intro']), subEn: _n(ch['intro'], en: true), onTap: () => push(c, FamilyDetail(ch: ch, fam: fam)));
          },
        ))],
      );
    });
  }
}

// ───────────────────────── detail ─────────────────────────

class FamilyDetail extends StatelessWidget {
  final Map<String, dynamic> ch, fam;
  const FamilyDetail({super.key, required this.ch, required this.fam});

  String? _pdf(String lang) {
    final id = ch['id']; final base = fam['pdfbase'] as String?;
    if (base == null) return null;
    if ((fam['pdfs'] as List?)?.contains(id) ?? false) return '$base${id}_$lang.pdf';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final people = {for (final p in List<Map<String, dynamic>>.from(ch['people'])) p['id'] as String: p};
    final rels = List<Map<String, dynamic>>.from(ch['rels'] ?? const []);
    final contra = List<Map<String, dynamic>>.from(ch['contra'] ?? const []);
    final book = ch['book'] as Map?;
    final pdf = _pdf(lang);
    final pdfEn = (fam['pdfsEn'] as List?)?.contains(ch['id']) ?? false ? '${fam['pdfbase']}${ch['id']}_en.pdf' : null;
    final bad = rels.where((r) => Rel.violent.contains(r['t'])).toList();
    return DCPage(
      eyebrow: '${ch['era']} · ${people.length} ${S.en('people')}', accent: d.emerald,
      title: _n(ch['title']), titleEn: _n(ch['title'], en: true), sub: _n(ch['intro']),
      slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
        Wrap(spacing: 10, runSpacing: 10, children: [
          if (book != null) GoldButton(text: S.r(lang, 'story'), icon: Icons.auto_stories_rounded, onPressed: () => push(context, StoryBook(book: Map<String, dynamic>.from(book), emoji: '${ch['emoji'] ?? ''}'))),
          if (pdf != null) LineButton(text: S.r(lang, 'pdf'), icon: Icons.download_rounded, onPressed: () => Downloads.pdf(context, pdf)),
          if (pdfEn != null) LineButton(text: 'PDF · English', icon: Icons.download_rounded, onPressed: () => Downloads.pdf(context, pdfEn)),
        ]),
        if (bad.isNotEmpty) ...[
          const SizedBox(height: 16),
          GlassCard(tint: d.ruby, padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.report_rounded, color: d.ruby), const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final r in bad) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(
                '${Rel.r(lang, r['t'])}: ${_n(people[r['a']])} → ${_n(people[r['b']])}',
                style: T.body(context, regional: true, lang: lang, size: 14.5, w: 600))),
            ])),
          ])),
        ],
        SectionHead(S.en('familyTree'), color: d.emerald),
        _Tree(people: people, rels: rels),
        if (rels.isNotEmpty) ...[
          SectionHead('${S.en('relations')} · ${rels.length}'),
          for (final r in rels) _RelCard(r: r, people: people),
        ],
        if (contra.isNotEmpty) ...[
          SectionHead(S.en('questions'), color: d.ruby),
          for (final q in contra) Padding(padding: const EdgeInsets.only(bottom: 12), child: GlassCard(tint: d.ruby, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.help_rounded, color: d.ruby), const SizedBox(width: 12),
            Expanded(child: Bi(r: q['n'], en: q['en'], gap: 8, style: (r) => T.body(context, regional: r, lang: lang, size: 15))),
          ]))),
        ],
      ]))],
    );
  }
}

/// Generations, oldest first. Tap a person for their story.
class _Tree extends StatelessWidget {
  final Map<String, Map<String, dynamic>> people; final List<Map<String, dynamic>> rels;
  const _Tree({required this.people, required this.rels});

  Map<String, int> _gens() {
    final g = <String, int>{};
    int gen(String id, [int depth = 0]) {
      if (g[id] != null) return g[id]!;
      if (depth > 60) return 0;
      final p = people[id]!;
      final ps = [p['father'], p['mother']].whereType<String>().where(people.containsKey).toList();
      final v = ps.isEmpty ? -1 : ps.map((x) => gen(x, depth + 1)).reduce((a, b) => a > b ? a : b) + 1;
      return g[id] = v;
    }
    for (final id in people.keys) { gen(id); }
    // people with no parents listed sit beside their partner
    for (var pass = 0; pass < 3; pass++) {
      for (final r in rels) {
        final a = r['a'], b = r['b'];
        if (g[a] == -1 && (g[b] ?? -1) >= 0) g[a] = g[b]!;
        if (g[b] == -1 && (g[a] ?? -1) >= 0) g[b] = g[a]!;
      }
    }
    g.updateAll((k, v) => v < 0 ? 0 : v);
    return g;
  }

  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    final g = _gens();
    final maxG = g.values.fold(0, (a, b) => a > b ? a : b);
    final ids = people.keys.toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var k = 0; k <= maxG; k++) ...[
        Padding(padding: const EdgeInsets.only(bottom: 8, top: 4), child: Text('${k + 1}', style: T.label(context, lang: lang, size: 12, color: d.muted, w: 700))),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final id in ids.where((i) => g[i] == k)) _PersonChip(p: people[id]!, people: people, rels: rels),
        ]),
        if (k < maxG) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Icon(Icons.south_rounded, size: 18, color: d.line)),
      ],
    ]);
  }
}

class _PersonChip extends StatelessWidget {
  final Map<String, dynamic> p; final Map<String, Map<String, dynamic>> people; final List<Map<String, dynamic>> rels;
  const _PersonChip({required this.p, required this.people, required this.rels});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    final col = p['sex'] == 'f' ? d.amethyst : d.sapphire;
    final hurt = rels.any((r) => Rel.violent.contains(r['t']) && (r['a'] == p['id'] || r['b'] == p['id']));
    return Material(
      color: col.withValues(alpha: .1),
      shape: StadiumBorder(side: BorderSide(color: hurt ? d.ruby : col.withValues(alpha: .5), width: hurt ? 1.6 : 1)),
      child: InkWell(customBorder: const StadiumBorder(), onTap: () => _personSheet(context, p, people, rels), child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(p['sex'] == 'f' ? Icons.female_rounded : Icons.male_rounded, size: 15, color: col),
          const SizedBox(width: 5),
          Text(_n(p), style: T.label(context, lang: lang, size: 13.5, w: 600)),
          if (hurt) ...[const SizedBox(width: 4), Icon(Icons.report_rounded, size: 14, color: d.ruby)],
        ]),
      )),
    );
  }
}

void _personSheet(BuildContext context, Map<String, dynamic> p, Map<String, Map<String, dynamic>> people, List<Map<String, dynamic>> rels) {
  final lang = AppScope.read(context).lang!;
  final kids = people.values.where((x) => x['father'] == p['id'] || x['mother'] == p['id']).toList();
  final mine = rels.where((r) => r['a'] == p['id'] || r['b'] == p['id']).toList();
  showModalBottomSheet(context: context, isScrollControlled: true, builder: (c) {
    final d = DC.of(c);
    return DraggableScrollableSheet(expand: false, initialChildSize: .6, maxChildSize: .92, builder: (c, sc) => ListView(controller: sc, padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), children: [
      Bi(r: p['n'], en: p['en'], style: (r) => T.display(c, regional: r, lang: lang, size: 30)),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final x in [p['father'], p['mother']].whereType<String>().where(people.containsKey))
          Badge2(_n(people[x]), color: d.teal, icon: Icons.north_rounded),
        for (final k in kids) Badge2(_n(k), color: d.emerald, icon: Icons.south_rounded),
      ]),
      if (p['note'] != null) ...[const SizedBox(height: 14), Bi(r: p['note']['n'], en: p['note']['en'], gap: 8, style: (r) => T.body(c, regional: r, lang: lang, size: 15.5))],
      for (final m in List.from(p['moments'] ?? const [])) ...[
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 6), child: Icon(Icons.circle, size: 7, color: d.gold)), const SizedBox(width: 10),
          Expanded(child: Bi(r: m['n'], en: m['en'], style: (r) => T.body(c, regional: r, lang: lang, size: 14.5))),
        ]),
      ],
      for (final r in mine) ...[const SizedBox(height: 12), _RelCard(r: r, people: people)],
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [for (final r in List<String>.from(p['refs'] ?? const [])) RefChip(r)]),
    ]));
  });
}

class _RelCard extends StatelessWidget {
  final Map<String, dynamic> r; final Map<String, Map<String, dynamic>> people;
  const _RelCard({required this.r, required this.people});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    final t = r['t'] as String;
    final col = Rel.violent.contains(t) ? d.ruby : Rel.illicit.contains(t) ? d.amber : d.emerald;
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(tint: Rel.illicit.contains(t) ? col : null, padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${_n(people[r['a']])}  —  ${_n(people[r['b']])}', style: T.title(context, regional: true, lang: lang, size: 17)),
      const SizedBox(height: 6),
      Badge2(Rel.label(lang, t), color: col, icon: Rel.violent.contains(t) ? Icons.report_rounded : Rel.illicit.contains(t) ? Icons.warning_amber_rounded : Icons.favorite_border_rounded),
      if (r['note'] != null) ...[const SizedBox(height: 8), Bi(r: r['note']['n'], en: r['note']['en'], style: (x) => T.body(context, regional: x, lang: lang, size: 14))],
      if ((r['refs'] as List?)?.isNotEmpty ?? false) ...[const SizedBox(height: 8), Wrap(spacing: 8, runSpacing: 8, children: [for (final x in List<String>.from(r['refs'])) RefChip(x)])],
    ])));
  }
}

// ───────────────────────── storybook ─────────────────────────

/// The family storybook: a page-turning reader with "did you know" notes and a quiz.
class StoryBook extends StatefulWidget {
  final Map<String, dynamic> book; final String emoji;
  const StoryBook({super.key, required this.book, required this.emoji});
  @override
  State<StoryBook> createState() => _StoryBookState();
}

class _StoryBookState extends State<StoryBook> {
  final _pc = PageController();
  int _p = 0;
  final _shown = <int>{};

  @override
  void dispose() { _pc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final b = widget.book;
    final steps = List<Map<String, dynamic>>.from(b['steps'] ?? const []);
    final quiz = List<Map<String, dynamic>>.from(b['quiz'] ?? const []);
    final pages = <Widget>[
      _page(context, [
        Center(child: Text(widget.emoji, style: const TextStyle(fontSize: 56, fontFamilyFallback: Fonts.emoji))),
        const SizedBox(height: 18),
        Bi(r: b['title']?['n'], en: b['title']?['en'], align: TextAlign.center, style: (r) => T.display(context, regional: r, lang: lang, size: 32)),
        const SizedBox(height: 18),
        Bi(r: b['intro']?['n'], en: b['intro']?['en'], gap: 10, style: (r) => T.body(context, regional: r, lang: lang, size: 16.5)),
      ]),
      for (var i = 0; i < steps.length; i++) _page(context, [
        Text('${i + 1} / ${steps.length}', style: T.label(context, lang: lang, size: 13, color: d.gold, w: 700)),
        const SizedBox(height: 12),
        Bi(r: steps[i]['story']?['n'], en: steps[i]['story']?['en'], gap: 12, style: (r) => T.body(context, regional: r, lang: lang, size: 17)),
        if (steps[i]['know'] != null) ...[
          const SizedBox(height: 18),
          GlassCard(tint: d.teal, padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.lightbulb_outline_rounded, color: d.teal), const SizedBox(width: 12),
            Expanded(child: Bi(r: steps[i]['know']['n'], en: steps[i]['know']['en'], gap: 6, style: (r) => T.body(context, regional: r, lang: lang, size: 14.5))),
          ])),
        ],
      ]),
      _page(context, [
        Center(child: Icon(Icons.auto_awesome_rounded, color: d.gold, size: 40)),
        const SizedBox(height: 16),
        Bi(r: b['end']?['n'], en: b['end']?['en'], gap: 12, style: (r) => T.body(context, regional: r, lang: lang, size: 16.5)),
      ]),
      if (quiz.isNotEmpty) _page(context, [
        Text(S.r(lang, 'quiz'), style: T.display(context, regional: true, lang: lang, size: 32)),
        const SizedBox(height: 14),
        for (var i = 0; i < quiz.length; i++) Padding(padding: const EdgeInsets.only(bottom: 12), child: GlassCard(
          tint: _shown.contains(i) ? d.emerald : null, padding: const EdgeInsets.all(14),
          onTap: () => setState(() => _shown.contains(i) ? _shown.remove(i) : _shown.add(i)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Bi(r: quiz[i]['q']?['n'], en: quiz[i]['q']?['en'], style: (r) => T.body(context, regional: r, lang: lang, size: 15.5, w: 600)),
            const SizedBox(height: 8),
            if (_shown.contains(i)) Bi(r: quiz[i]['a']?['n'], en: quiz[i]['a']?['en'], style: (r) => T.body(context, regional: r, lang: lang, size: 15, color: d.emerald))
            else Row(children: [Icon(Icons.touch_app_outlined, size: 16, color: d.muted), const SizedBox(width: 6), Text('?', style: T.label(context, lang: lang, color: d.muted))]),
          ]),
        )),
      ]),
    ];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarField(child: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 4, 16, 0), child: Row(children: [
          IconButton(icon: Icon(Icons.close_rounded, color: d.ink), onPressed: () => Navigator.pop(context)),
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
            value: (_p + 1) / pages.length, minHeight: 5, backgroundColor: d.surface2, color: d.gold))),
          const SizedBox(width: 12),
          Text('${_p + 1}/${pages.length}', style: T.label(context, lang: lang, size: 13, color: d.muted)),
        ])),
        Expanded(child: PageView(controller: _pc, onPageChanged: (i) => setState(() => _p = i), children: pages)),
        Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: Row(children: [
          IconButton.outlined(onPressed: _p == 0 ? null : () => _pc.previousPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic),
              style: IconButton.styleFrom(side: BorderSide(color: d.line), minimumSize: const Size(52, 52)), icon: Icon(Icons.arrow_back_rounded, color: d.ink)),
          const SizedBox(width: 12),
          Expanded(child: _p < pages.length - 1
              ? GoldButton(text: S.r(lang, 'continue'), icon: Icons.arrow_forward_rounded, onPressed: () => _pc.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic))
              : GoldButton(text: '✓', icon: Icons.check_rounded, onPressed: () => Navigator.pop(context))),
        ])),
      ]))),
    );
  }

  Widget _page(BuildContext c, List<Widget> kids) => ListView(padding: const EdgeInsets.fromLTRB(22, 18, 22, 24), children: [
        GlassCard(padding: const EdgeInsets.fromLTRB(20, 22, 20, 22), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kids)),
      ]);
}
