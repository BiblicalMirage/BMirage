import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';
import 'contra.dart';
import 'prophecy_show.dart';

/// Failed prophecies, Old and New Testament, from the contradictions data, with the
/// animated investigation of the virgin-birth prophecy at the top.
class FailedProphecies extends StatelessWidget {
  const FailedProphecies({super.key});

  static const groups = <(String, List<String>)>[
    ('propNTclaim', ['prophets_05', 'prophets_06', 'prophets_13', 'prophets_14', 'prophets_16', 'prophets_15', 'prophets_03']),
    ('propNTfail', ['end_times_05', 'end_times_10', 'end_times_04', 'passion_10', 'resurrection_01']),
    ('propOT', ['prophets_01', 'prophets_02', 'prophets_07', 'prophets_08', 'prophets_09', 'prophets_10', 'prophets_12']),
  ];
  static int get count => groups.fold(0, (a, g) => a + g.$2.length);

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<Map<String, dynamic>>(future: Repo.contra(lang), builder: (c, data) {
      final byId = {for (final i in List<Map<String, dynamic>>.from(data['items'])) i['id']: i};
      final cols = [d.amethyst, d.ruby, d.amber];
      return DCPage(
        eyebrow: '${S.en('failedProph')} · $count', accent: d.emerald,
        title: S.r(lang, 'failedProph'), titleEn: S.english('failedProph'), sub: S.r(lang, 'failedPropSub'),
        slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
          const ShowBanner(),
          for (var g = 0; g < groups.length; g++) ...[
            SectionHead(S.pair(lang, groups[g].$1), color: cols[g]),
            for (final id in groups[g].$2)
              if (byId[id] != null) _ProphecyCard(it: byId[id]!, color: cols[g]),
          ],
        ]))],
      );
    });
  }
}

/// "The prophecy said … / Read in context …" card.
class _ProphecyCard extends StatelessWidget {
  final Map<String, dynamic> it; final Color color;
  const _ProphecyCard({required this.it, required this.color});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final sides = List<Map<String, dynamic>>.from(it['sides']);
    Widget line(IconData ic, Color col, String label, Map<String, dynamic> s) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 2), child: Icon(ic, size: 18, color: col)), const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: T.label(context, lang: lang, size: 12, color: col, w: 700)),
        const SizedBox(height: 2),
        Text(pick(s['te'], s['en']), maxLines: 3, overflow: TextOverflow.ellipsis, style: T.body(context, regional: S.ui != 'en', lang: lang, size: 14, color: d.ink)),
        Text((s['refs'] as List).join(' · '), style: T.label(context, lang: lang, size: 11.5, color: d.muted, w: 500)),
      ])),
    ]);
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: GlassCard(
      tint: color, padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      onTap: () => push(context, ContraDetail(item: it)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Bi(r: it['title_te'], en: it['title_en'], maxLines: 3, gap: 2, style: (r) => T.title(context, regional: r, lang: lang, size: 17.5),
              enStyle: T.body(context, regional: false, lang: lang, size: 14, w: 560))),
          Icon(Icons.chevron_right_rounded, color: d.muted),
        ]),
        const SizedBox(height: 10),
        line(Icons.record_voice_over_rounded, d.gold, S.r(lang, 'claim'), sides[0]),
        if (sides.length > 1) ...[const SizedBox(height: 8), line(Icons.close_rounded, d.ruby, S.r(lang, 'inContext'), sides[1])],
      ]),
    ));
  }
}

/// Glowing card that opens the animated investigation (home page and prophecy page).
class ShowBanner extends StatefulWidget {
  const ShowBanner({super.key});
  @override
  State<ShowBanner> createState() => _ShowBannerState();
}

class _ShowBannerState extends State<ShowBanner> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  @override
  void dispose() { _a.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return GlassCard(
      tint: d.emerald, padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      onTap: () => push(context, const ProphecyShowScreen()),
      child: Row(children: [
        AnimatedBuilder(animation: _a, builder: (c, _) {
          final p = (1 + (_a.value * 2 - 1).abs()) / 2;
          return Container(
            width: 58, height: 58,
            decoration: BoxDecoration(shape: BoxShape.circle, color: d.emerald.withValues(alpha: .18), border: Border.all(color: d.emerald, width: 1.5),
                boxShadow: [BoxShadow(color: d.emerald.withValues(alpha: .5 * p), blurRadius: 18 * p, spreadRadius: 2 * p)]),
            child: Icon(Icons.play_arrow_rounded, color: d.emerald, size: 34),
          );
        }),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(S.r(lang, 'watchShow'), style: T.label(context, lang: lang, size: 12, color: d.emerald, w: 700)),
          const SizedBox(height: 4),
          Text(S.r(lang, 'showTitle'), style: T.title(context, regional: S.ui != 'en', lang: lang, size: 18.5)),
          const SizedBox(height: 2),
          Text(S.r(lang, 'showSub'), style: T.body(context, regional: S.ui != 'en', lang: lang, size: 13, color: d.muted)),
        ])),
      ]),
    );
  }
}
