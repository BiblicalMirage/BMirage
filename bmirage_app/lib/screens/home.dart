import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';
import 'search.dart';
import 'boothulu.dart';
import 'contra.dart';
import 'families.dart';
import 'gospels.dart';
import 'pamphlets.dart';
import '../data/law_vs_life.dart';
import 'prophecies.dart';
import 'simple_contra.dart';
import 'videos.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _q;

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!;
    final d = DC.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarField(child: Loader<Map<String, dynamic>>(
        future: Repo.hub(lang),
        builder: (c, hub) {
          final featured = List<Map<String, dynamic>>.from(hub['featured'] ?? const []);
          final day = DateTime.now().difference(DateTime(2026)).inDays;
          final qi = featured.isEmpty ? 0 : (_q ?? day) % featured.length;
          final topics = List<Map<String, dynamic>>.from(hub['topics'] ?? const []);
          return CustomScrollView(slivers: [
            SliverSafeArea(bottom: false, sliver: SliverToBoxAdapter(child: _Header(lang: lang))),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverList.list(children: [
                Text(S.r(lang, 'tagline'), style: T.display(c, regional: true, lang: lang, size: 34)),
                const SizedBox(height: 10),
                Text(S.r(lang, 'checkBible'), style: T.body(c, regional: true, lang: lang, size: 15, color: d.muted)),
                const SizedBox(height: 22),
                if (featured.isNotEmpty) _QuestionCard(f: featured[qi], onNext: () => setState(() => _q = math.Random().nextInt(featured.length))),
                const SizedBox(height: 22),
                const ShowBanner(),
                const SizedBox(height: 26),
                Eyebrow(S.en('explore')),
                const SizedBox(height: 12),
                _SectionGrid(hub: hub),
                const SizedBox(height: 28),
                Eyebrow('${S.en('contra')} · ${hub['contra_topics'] ?? topics.length} ${S.en('topics')}'),
                const SizedBox(height: 12),
              ]),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 96 + 44 * MediaQuery.textScalerOf(c).scale(1), child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal,
              itemCount: topics.length, separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (c, i) => _TopicChipCard(t: topics[i]),
            ))),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ]);
        },
      )),
    );
  }
}

class _Header extends StatelessWidget {
  final String lang;
  const _Header({required this.lang});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
      child: Row(children: [
        const StarMark(size: 42), const SizedBox(width: 12),
        Expanded(child: Text.rich(TextSpan(children: [
          TextSpan(text: 'Biblical ', style: T.title(context, regional: false, lang: lang, size: 21)),
          TextSpan(text: 'Mirage', style: T.title(context, regional: false, lang: lang, size: 21, color: d.gold)),
        ]))),
        const SearchButton(),
        _LangSwitch(lang: lang),
      ]),
    );
  }
}

class _LangSwitch extends StatelessWidget {
  final String lang;
  const _LangSwitch({required this.lang});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final st = AppScope.of(context);
    return PopupMenuButton<String>(
      tooltip: S.r(lang, 'language'),
      color: d.surface,
      onSelected: st.setChoice,
      itemBuilder: (_) => [for (final c in S.choices) PopupMenuItem(value: c, child: Row(children: [
        Expanded(child: Text(S.choiceName(c), style: T.label(context, lang: c == 'en' ? lang : c, size: 15.5, color: c == st.choice ? d.gold : d.ink, w: 650))),
        if (c == st.choice) Icon(Icons.check_rounded, size: 18, color: d.gold),
      ]))],
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: d.line), color: d.surface.withValues(alpha: .7)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.translate_rounded, size: 16, color: d.gold), const SizedBox(width: 6),
          Text(S.choiceName(st.choice), style: T.label(context, lang: lang, size: 14, w: 650)),
          const SizedBox(width: 2), Icon(Icons.expand_more_rounded, size: 18, color: d.muted),
        ]),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final Map<String, dynamic> f; final VoidCallback onNext;
  const _QuestionCard({required this.f, required this.onNext});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final col = dataColor(context, f['color'] as String?);
    return GlassCard(
      tint: col, padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.help_outline_rounded, size: 18, color: col), const SizedBox(width: 8),
          Expanded(child: Text(S.pair(lang, 'qotd'), style: T.label(context, lang: lang, size: 13, color: col, w: 650))),
        ]),
        const SizedBox(height: 12),
        Bi(r: f['title_te'], en: f['title_en'], style: (r) => T.title(context, regional: r, lang: lang, size: 22)),
        const SizedBox(height: 10),
        Bi(r: f['q_te'], en: f['q_en'], style: (r) => T.body(context, regional: r, lang: lang, size: 15.5)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final r in List<String>.from(f['refs'] ?? const [])) RefChip(r)]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: DC.goldFill, foregroundColor: d.onGold, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ContraDetail.byId(f['id'] as String))),
            icon: const Icon(Icons.menu_book_rounded, size: 18),
            label: Text(S.r(lang, 'readVerses'), style: T.label(context, lang: lang, size: 14.5, color: d.onGold, w: 700), overflow: TextOverflow.ellipsis),
          )),
          const SizedBox(width: 10),
          IconButton.outlined(
            tooltip: S.en('another'), onPressed: onNext,
            style: IconButton.styleFrom(side: BorderSide(color: d.line), minimumSize: const Size(48, 48)),
            icon: Icon(Icons.casino_outlined, color: d.gold),
          ),
        ]),
      ]),
    );
  }
}

class _SectionGrid extends StatelessWidget {
  final Map<String, dynamic> hub;
  const _SectionGrid({required this.hub});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final items = [
      ('videos', Icons.smart_display_rounded, d.gold, '${hub['contra_topics'] ?? (hub['topics'] as List?)?.length ?? 24}', S.r(lang, 'topics'), () => const VideosScreen()),
      ('gospels', Icons.auto_stories_rounded, d.amethyst, '11', S.r(lang, 'texts'), () => const GospelList()),
      ('contra', Icons.balance_rounded, d.ruby, '${hub['contra'] ?? 707}', S.r(lang, 'questions'), () => const ContraTopics()),
      ('simpleContra', Icons.compare_arrows_rounded, d.teal, '${(hub['direct'] as int? ?? 353) + LawVsLife.cases.length}', S.r(lang, 'questions'), () => const SimpleContra()),
      ('failedProph', Icons.visibility_off_outlined, d.emerald, '${FailedProphecies.count}', S.r(lang, 'prophecies'), () => const FailedProphecies()),
      ('families', Icons.account_tree_rounded, d.emerald, '21', S.r(lang, 'chapters'), () => const FamilyList()),
      ('pamphlets', Icons.description_rounded, d.sapphire, '${hub['pamphlets'] ?? 23}', S.r(lang, 'pamphlets'), () => const PamphletList()),
      ('boothulu', Icons.warning_amber_rounded, d.amber, '${hub['boothulu'] ?? 117}', S.r(lang, 'passages'), () => const BoothuluList()),
    ];
    return LayoutBuilder(builder: (c, box) {
      final cols = box.maxWidth > 560 ? 3 : 2;
      final w = (box.maxWidth - 12 * (cols - 1)) / cols;
      return Wrap(spacing: 12, runSpacing: 12, children: [
        for (final it in items)
          SizedBox(width: (it.$1 == 'boothulu' || it.$1 == 'videos') && cols == 2 ? box.maxWidth : w, child: GlassCard(
            tint: it.$3, padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => it.$6())),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, color: it.$3.withValues(alpha: .16)),
                    child: Icon(it.$2, color: it.$3, size: 22)),
                const Spacer(),
                Icon(Icons.arrow_forward_rounded, size: 18, color: it.$3),
              ]),
              const SizedBox(height: 14),
              Text(it.$4, style: T.display(context, regional: false, lang: lang, size: 34).copyWith(color: it.$3, height: 1)),
              Text(it.$5, style: T.label(context, lang: lang, size: 12.5, color: d.muted, w: 500)),
              const SizedBox(height: 8),
              Text(S.r(lang, it.$1), style: T.title(context, regional: true, lang: lang, size: 18), maxLines: 2),
              if (S.alsoEnglish) Text(S.english(it.$1), style: T.label(context, lang: lang, size: 12.5, color: d.muted, w: 500), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          )),
      ]);
    });
  }
}

class _TopicChipCard extends StatelessWidget {
  final Map<String, dynamic> t;
  const _TopicChipCard({required this.t});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final col = dataColor(context, t['color'] as String?);
    return SizedBox(width: 190, child: GlassCard(
      tint: col, padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ContraList(topicId: t['id'] as String))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('${t['icon'] ?? ''}', style: const TextStyle(fontSize: 20, fontFamilyFallback: Fonts.emoji)), const Spacer(),
          Text('${t['n'] ?? ''}', style: T.label(context, lang: lang, size: 13, color: col, w: 700)),
        ]),
        const Spacer(),
        Text(pick(t['te'], t['en']), style: T.title(context, regional: true, lang: lang, size: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
        if (S.alsoEnglish) Text('${t['en'] ?? ''}', style: T.label(context, lang: lang, size: 12, color: d.muted, w: 450), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ));
  }
}
