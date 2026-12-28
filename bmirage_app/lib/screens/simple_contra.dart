import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/law_verses.dart';
import '../data/law_vs_life.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/share.dart';
import '../widgets/story.dart';
import '../widgets/ui.dart';
import 'contra.dart';
import 'pamphlets.dart';
import 'topic_show.dart';

/// The direct contradictions (two passages that cannot both be true), one card at a time:
/// passage A against passage B, swipe for the next. Uses the contradictions data.
bool isDirect(Map<String, dynamic> i) => i['k'] == 'contradiction' && (i['sides'] as List).length == 2;

class SimpleContra extends StatefulWidget {
  const SimpleContra({super.key});
  @override
  State<SimpleContra> createState() => _SimpleContraState();
}

class _SimpleContraState extends State<SimpleContra> {
  final _pc = PageController();
  String? _topic;
  bool _law = true; // 'Law vs life' first, then 'Verse vs verse'
  int _page = 0;
  List<int>? _order; // shuffled order, null = book order

  @override
  void dispose() { _pc.dispose(); super.dispose(); }

  void _go(int i, int n) {
    if (n == 0) return;
    _pc.animateToPage(i.clamp(0, n - 1), duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarField(child: Loader<List<Object>>(future: Future.wait([Repo.contra(lang), Repo.verses(lang)]), builder: (c, r) {
        final data = r[0] as Map<String, dynamic>; final verses = r[1] as Map<String, dynamic>;
        final verse = List<Map<String, dynamic>>.from(data['items']).where(isDirect).toList();
        final law = LawVsLife.items(lang);
        final all = _law ? law : verse;
        final topicList = _law ? LawVsLife.topics(lang) : List<Map<String, dynamic>>.from(data['topics']);
        final topics = [for (final t in topicList) if (all.any((i) => i['t'] == t['id'])) t];
        final byId = {for (final t in topics) t['id']: t};
        var items = _topic == null ? all : all.where((i) => i['t'] == _topic).toList();
        if (_order != null && _order!.length == items.length) items = [for (final k in _order!) items[k]];
        final n = items.length;
        return SafeArea(child: Column(children: [
          // header
          Padding(padding: const EdgeInsets.fromLTRB(4, 4, 12, 0), child: Row(children: [
            IconButton(tooltip: MaterialLocalizations.of(c).backButtonTooltip, icon: Icon(Icons.arrow_back_rounded, color: d.ink), onPressed: () => Navigator.of(c).maybePop()),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(S.r(lang, 'simpleContra'), maxLines: 1, overflow: TextOverflow.ellipsis, style: T.title(c, regional: S.ui != 'en', lang: lang, size: 21)),
              Text(S.r(lang, 'simpleContraSub'), maxLines: 2, overflow: TextOverflow.ellipsis, style: T.body(c, regional: S.ui != 'en', lang: lang, size: 13, color: d.muted)),
            ])),
            IconButton(tooltip: S.r(lang, 'pamphlets'), icon: Icon(Icons.description_outlined, color: d.gold), onPressed: () => _shortPamphlets(c, lang)),
            IconButton(tooltip: S.en('another'), icon: Icon(Icons.shuffle_rounded, color: _order != null ? d.gold : d.muted), onPressed: () {
              setState(() => _order = _order != null ? null : (List.generate(n, (k) => k)..shuffle(math.Random())));
              if (_pc.hasClients) _pc.jumpToPage(0);
            }),
          ])),
          // mode switch
          Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Row(children: [
            Expanded(child: _Mode(label: S.r(lang, 'lawVsLife'), count: law.length, selected: _law, color: d.ruby, onTap: () => _setMode(true))),
            const SizedBox(width: 8),
            Expanded(child: _Mode(label: S.r(lang, 'verseVsVerse'), count: verse.length, selected: !_law, color: d.sapphire, onTap: () => _setMode(false))),
          ])),
          // topic chips
          SizedBox(height: 50, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(16, 6, 16, 6), children: [
            _Chip(label: '${S.r(lang, 'all')} · ${all.length}', selected: _topic == null, color: d.gold, onTap: () => _setTopic(null)),
            for (final t in topics) _Chip(
              label: '${t['icon'] ?? ''} ${pick(t['title_te'], t['title_en'])}', selected: _topic == t['id'],
              color: dataColor(c, t['color']), onTap: () => _setTopic(_topic == t['id'] ? null : t['id'] as String)),
          ])),
          Expanded(child: n == 0 ? const SizedBox() : PageView.builder(
            controller: _pc, itemCount: n,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (c, i) => _Card(key: ValueKey(items[i]['id']), it: items[i], topic: byId[items[i]['t']], law: _law, verses: verses),
          )),
          // footer
          Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 10), child: Row(children: [
            IconButton.outlined(tooltip: '‹', onPressed: _page > 0 ? () => _go(_page - 1, n) : null,
                style: IconButton.styleFrom(side: BorderSide(color: d.line), minimumSize: const Size(48, 48)), icon: Icon(Icons.chevron_left_rounded, color: d.ink)),
            Expanded(child: Column(children: [
              Text('${n == 0 ? 0 : _page + 1} / $n', style: T.label(c, lang: lang, size: 14, color: d.gold, w: 700)),
              const SizedBox(height: 6),
              ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
                value: n == 0 ? 0 : (_page + 1) / n, minHeight: 4, backgroundColor: d.line, color: d.gold)),
            ])),
            IconButton.outlined(tooltip: '›', onPressed: _page < n - 1 ? () => _go(_page + 1, n) : null,
                style: IconButton.styleFrom(side: BorderSide(color: d.line), minimumSize: const Size(48, 48)), icon: Icon(Icons.chevron_right_rounded, color: d.ink)),
          ])),
        ]));
      })),
    );
  }

  /// The two short pamphlets (Bible against Bible, Shameful relations), from the site's pamphlet data.
  Future<void> _shortPamphlets(BuildContext c, String lang) async {
    final data = await Repo.pamphlets(lang);
    if (!c.mounted) return;
    final ps = [for (final p in List<Map<String, dynamic>>.from(data['PAMPHLETS'])) if (p['category'] == 'short') p];
    final d = DC.of(c);
    showModalBottomSheet(context: c, showDragHandle: true, builder: (sc) => SafeArea(child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final p in ps) Padding(padding: const EdgeInsets.only(bottom: 10), child: EntryCard(
          color: dataColor(sc, p['color']), icon: Icons.description_rounded, r: p['title_te'], en: p['title_en'],
          sub: p['subtitle_te'], subEn: p['subtitle_en'], meta: '${(p['points'] as List).length} · ${S.r(lang, 'pamphlets')}',
          onTap: () { Navigator.of(sc).pop(); push(c, PamphletReader(p: p)); })),
        if (ps.isEmpty) Text('—', style: TextStyle(color: d.muted)),
      ]),
    )));
  }

  void _setMode(bool law) {
    if (law == _law) return;
    setState(() { _law = law; _topic = null; _order = null; _page = 0; });
    if (_pc.hasClients) _pc.jumpToPage(0);
  }

  void _setTopic(String? t) {
    setState(() { _topic = t; _order = null; _page = 0; });
    if (_pc.hasClients) _pc.jumpToPage(0);
  }
}

class _Mode extends StatelessWidget {
  final String label; final int count; final bool selected; final Color color; final VoidCallback onTap;
  const _Mode({required this.label, required this.count, required this.selected, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    return Semantics(button: true, selected: selected, child: InkWell(
      borderRadius: BorderRadius.circular(14), onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
            color: selected ? color.withValues(alpha: .24) : d.surface.withValues(alpha: .5),
            border: Border.all(color: selected ? color : d.line, width: selected ? 1.6 : 1)),
        child: Center(child: Text('$label · $count', textAlign: TextAlign.center, maxLines: 2,
            style: T.label(context, lang: lang, size: 13.5, color: selected ? d.ink : d.muted, w: selected ? 750 : 560))),
      ),
    ));
  }
}

class _Chip extends StatelessWidget {
  final String label; final bool selected; final Color color; final VoidCallback onTap;
  const _Chip({required this.label, required this.selected, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    return Padding(padding: const EdgeInsets.only(right: 8), child: InkWell(
      borderRadius: BorderRadius.circular(99), onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(99),
            color: selected ? color.withValues(alpha: .22) : d.surface.withValues(alpha: .6), border: Border.all(color: selected ? color : d.line)),
        child: Text(label, style: T.label(context, lang: lang, size: 13, color: selected ? d.ink : d.muted, w: selected ? 700 : 560)),
      ),
    ));
  }
}

/// One contradiction: passage A slides in from the left, passage B from the right, a VS spark between.
class _Card extends StatelessWidget {
  final Map<String, dynamic> it; final Map<String, dynamic>? topic; final bool law; final Map<String, dynamic> verses;
  const _Card({super.key, required this.it, this.topic, this.law = false, this.verses = const {}});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final sides = List<Map<String, dynamic>>.from(it['sides']);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 1100), curve: Curves.linear,
      builder: (c, t, _) {
        double seg(double a, double b) => Curves.easeOutCubic.transform(((t - a) / (b - a)).clamp(0, 1));
        return SingleChildScrollView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 18), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Opacity(opacity: seg(0, .3), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (topic != null) Text('${topic!['icon'] ?? ''}  ${pick(topic!['title_te'], topic!['title_en'])}',
                style: T.label(c, lang: lang, size: 12.5, color: dataColor(c, topic!['color']), w: 650)),
            const SizedBox(height: 8),
            Bi(r: it['title_te'], en: it['title_en'], style: (r) => T.title(c, regional: r, lang: lang, size: 22)),
          ])),
          const SizedBox(height: 16),
          Transform.translate(offset: Offset(-40 * (1 - seg(.1, .5)), 0), child: Opacity(opacity: seg(.1, .45),
              child: _Side(verses: verses, side: sides[0], color: d.sapphire, label: law ? '📜' : 'A', title: S.r(lang, law ? 'ruleSays' : 'sideA')))),
          SizedBox(height: 64, child: Center(child: Transform.scale(scale: .4 + .6 * Curves.elasticOut.transform(((t - .45) / .55).clamp(0, 1)),
              child: law ? _Arrow(t: t) : _Vs(t: t)))),
          Transform.translate(offset: Offset(40 * (1 - seg(.3, .7)), 0), child: Opacity(opacity: seg(.3, .65),
              child: _Side(verses: verses, side: sides[1], color: d.ruby, label: law ? '⚠' : 'B', title: S.r(lang, law ? 'butDid' : 'sideB')))),
          const SizedBox(height: 16),
          Opacity(opacity: seg(.7, 1), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.bolt_rounded, color: d.amber, size: 20), const SizedBox(width: 6),
              Expanded(child: Text(S.pair(lang, law ? 'lawBroken' : 'bothCant'), style: T.label(c, lang: lang, size: 14, color: d.amber, w: 700))),
            ]),
            const SizedBox(height: 8),
            if (!law && hasStory(it['id'] as String?)) Padding(padding: const EdgeInsets.only(bottom: 10), child: GoldButton(text: S.r(lang, 'watch'), icon: Icons.smart_display_rounded,
                onPressed: () => push(c, TopicShowScreen(topicId: it['t'] as String, startId: it['id'] as String, autoPlay: true)))),
            ShareRow(text: () => cardText(it, law, verses, lang), subject: pick(it['title_te'], it['title_en'])),
            if (!law) Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => push(c, ContraDetail(item: it)),
                icon: Icon(Icons.menu_book_rounded, size: 16, color: d.gold),
                label: Text(S.r(lang, 'readVerses'), style: T.label(c, lang: lang, size: 13.5, color: d.gold, w: 650)))),
          ])),
        ]));
      },
    );
  }
}

class _Side extends StatelessWidget {
  final Map<String, dynamic> side, verses; final Color color; final String label, title;
  const _Side({required this.side, required this.color, required this.label, required this.title, this.verses = const {}});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final refs = List<String>.from(side['refs'] ?? const []);
    return GlassCard(tint: color, padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 28, height: 28, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: .2), border: Border.all(color: color)),
            child: Text(label, style: T.label(context, lang: lang, size: 13, color: color, w: 800))),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: T.label(context, lang: lang, size: 13, color: d.muted, w: 600))),
      ]),
      const SizedBox(height: 10),
      Bi(r: side['te'], en: side['en'], gap: 8, style: (r) => T.body(context, regional: r, lang: lang, size: 16.5, w: 500)),
      for (final r in refs) ...[const SizedBox(height: 10), _Quote(ref: r, verses: verses, color: color)],
    ]));
  }
}

class _Vs extends StatelessWidget {
  final double t;
  const _Vs({required this.t});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    return Container(
      width: 52, height: 52, alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: d.surface,
          border: Border.all(color: d.amber, width: 2),
          boxShadow: [BoxShadow(color: d.amber.withValues(alpha: .45 * t), blurRadius: 22, spreadRadius: 2)]),
      child: Text('VS', style: T.label(context, lang: lang, size: 15, color: d.amber, w: 800)),
    );
  }
}

/// Law-mode connector: a downward arrow from the command to what was done.
class _Arrow extends StatelessWidget {
  final double t;
  const _Arrow({required this.t});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    return Container(
      width: 52, height: 52, alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: d.surface,
          border: Border.all(color: d.amber, width: 2),
          boxShadow: [BoxShadow(color: d.amber.withValues(alpha: .45 * t), blurRadius: 22, spreadRadius: 2)]),
      child: Icon(Icons.arrow_downward_rounded, color: d.amber, size: 26),
    );
  }
}

/// "Genesis 12:13" -> "ఆదికాండము 12:13" (book name in the reading language).
String refLabel(String ref, String lang) {
  final m = RegExp(r'^((?:[123] )?[A-Z][A-Za-z]+(?: of [A-Z][a-z]+)?) (.+)$').firstMatch(ref);
  final names = LawVerses.books[lang];
  if (m == null || names == null) return ref;
  final i = BibleLinks.books.indexOf(m.group(1)!);
  return i < 0 ? ref : '${names[i]} ${m.group(2)}';
}

/// "Genesis 20:2" in the reading language, with the English reference beside it.
String refLine(String ref, String lang) => S.ui == 'en' ? ref : '${refLabel(ref, lang)}  ·  $ref';

/// The text of one verse in the reading language (English text in English mode), without quotes.
String verseText(String ref, String lang, Map<String, dynamic> verses) {
  final law = LawVerses.text[ref];
  final v = verses[ref] as Map<String, dynamic>?;
  String txt;
  if (S.ui == 'en') {
    txt = law?['en'] ?? '${v?['en'] ?? ''}';
  } else {
    final reg = '${v?['te'] ?? ''}'.trim().isNotEmpty ? '${v!['te']}' : '${v?['m'] ?? ''}';
    txt = law?[lang] ?? reg;
    if (txt.trim().isEmpty) txt = law?['en'] ?? '${v?['en'] ?? ''}';
  }
  txt = txt.trim();
  if (!ref.contains('-') && !ref.contains(',')) txt = txt.replaceFirst(RegExp(r'^\d+\s+'), '');
  return txt.replaceAll(RegExp(r'^[“"]+|[”"]+$'), '').trim();
}

/// One verse for copying / sharing: "“…”\n— Reference".
String quoteText(String ref, String lang, Map<String, dynamic> verses) {
  final t = verseText(ref, lang, verses);
  return '${t.isEmpty ? '' : '“$t”\n'}— ${refLine(ref, lang)}\n${siteLink(lang)}';
}

/// A whole contradiction card as plain text: title, both sides with their verses, the verdict, the web link.
String cardText(Map<String, dynamic> it, bool law, Map<String, dynamic> verses, String lang) {
  final b = StringBuffer(pick(it['title_te'], it['title_en']))..writeln()..writeln();
  final sides = List<Map<String, dynamic>>.from(it['sides']);
  for (var i = 0; i < sides.length; i++) {
    final head = law ? S.r(lang, i == 0 ? 'ruleSays' : 'butDid') : S.r(lang, i == 0 ? 'sideA' : 'sideB');
    b.writeln('${law ? (i == 0 ? '📜' : '⚠') : 'AB'[i]} $head: ${pick(sides[i]['te'], sides[i]['en'])}');
    for (final r in List<String>.from(sides[i]['refs'] ?? const [])) {
      final t = verseText(r, lang, verses);
      if (t.isNotEmpty) b.writeln('“$t”');
      b.writeln('— ${refLine(r, lang)}');
    }
    b.writeln();
  }
  if (law || isDirect(it)) b.writeln('⚡ ${S.r(lang, law ? 'lawBroken' : 'bothCant')}');
  final ex = pick(it['ex_te'], it['ex_en']);
  if (ex.isNotEmpty) b..writeln()..writeln('💡 $ex');
  final q = pick(it['q_te'], it['q_en']);
  if (q.isNotEmpty) b..writeln()..writeln('❓ $q');
  b..writeln()..write(law || isDirect(it) ? siteLink(lang, '${it['id']}') : '${siteLink(lang)}contradictions.html#i=${it['id']}');
  return b.toString();
}

/// The verse itself, in quotes, with its reference — in the reading language
/// (English text in English mode). Tap for the Bible links.
class _Quote extends StatelessWidget {
  final String ref; final Map<String, dynamic> verses; final Color color;
  const _Quote({required this.ref, required this.verses, required this.color});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final english = S.ui == 'en';
    final txt = verseText(ref, lang, verses);
    final label = refLine(ref, lang);
    return Semantics(button: true, label: ref, child: InkWell(
      borderRadius: BorderRadius.circular(12), onTap: () => showRefSheet(context, ref),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(color: d.surface2.withValues(alpha: d.dark ? .5 : .65), borderRadius: BorderRadius.circular(12),
            border: Border(left: BorderSide(color: color, width: 3))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (txt.isNotEmpty) Text('“$txt”', style: T.body(context, regional: !english, lang: lang, size: 14.5, color: d.ink).copyWith(fontStyle: english ? FontStyle.italic : FontStyle.normal, height: 1.5)),
          const SizedBox(height: 6),
          Row(children: [
            Icon(Icons.menu_book_rounded, size: 14, color: d.gold), const SizedBox(width: 6),
            Expanded(child: Text(label, style: T.label(context, lang: lang, size: 12.5, color: d.gold, w: 700))),
            ShareIcons(text: () => quoteText(ref, lang, verses)),
          ]),
        ]),
      ),
    ));
  }
}
