import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';
import 'search.dart';
import 'topic_show.dart';

/// "Videos" tab: every contradictions topic as an animated video (Genesis first).
class VideosScreen extends StatelessWidget {
  const VideosScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!;
    return Loader<Map<String, dynamic>>(future: Repo.contra(lang), builder: (c, data) {
      final topics = List<Map<String, dynamic>>.from(data['topics']);
      return DCPage(
        eyebrow: '${S.en('videos')} · ${topics.length}', title: S.r(lang, 'videos'), titleEn: S.en('videos'), sub: S.r(lang, 'videosSub'),
        actions: const [SearchButton()],
        slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.builder(
          itemCount: topics.length,
          itemBuilder: (c, i) => _VideoCard(topic: topics[i], no: i + 1),
        ))],
      );
    });
  }
}

class _VideoCard extends StatefulWidget {
  final Map<String, dynamic> topic; final int no;
  const _VideoCard({required this.topic, required this.no});
  @override
  State<_VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<_VideoCard> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
  @override
  void dispose() { _a.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context); final t = widget.topic;
    final color = dataColor(context, t['color'], fallback: d.gold);
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: GlassCard(
      tint: color, padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      onTap: () => push(context, TopicShowScreen(topicId: t['id'])),
      child: Row(children: [
        // little "screen" with the topic emoji and a breathing play button
        AnimatedBuilder(animation: _a, builder: (c, _) {
          final p = (1 + (_a.value * 2 - 1).abs()) / 2;
          return Container(
            width: 92, height: 72,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: color.withValues(alpha: .16), border: Border.all(color: color.withValues(alpha: .6)),
                boxShadow: [BoxShadow(color: color.withValues(alpha: .35 * p), blurRadius: 16 * p)]),
            child: Stack(alignment: Alignment.center, children: [
              Positioned(left: 8, top: 6, child: Text('${t['icon'] ?? ''}', style: const TextStyle(fontSize: 22, fontFamilyFallback: Fonts.emoji))),
              Positioned(right: 8, bottom: 6, child: Container(
                width: 34, height: 34,
                decoration: BoxDecoration(shape: BoxShape.circle, color: DC.goldFill, boxShadow: [BoxShadow(color: d.gold.withValues(alpha: .5 * p), blurRadius: 10 * p, spreadRadius: 1.5 * p)]),
                child: Icon(Icons.play_arrow_rounded, color: d.onGold, size: 24))),
            ]),
          );
        }),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${widget.no} · ${t['n']} ${S.r(lang, 'scenes')}', style: T.label(context, lang: lang, size: 12, color: color, w: 650), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Bi(r: t['title_te'], en: t['title_en'], maxLines: 3, gap: 2, style: (r) => T.title(context, regional: r, lang: lang, size: 17.5),
              enStyle: T.body(context, regional: false, lang: lang, size: 14, w: 560)),
        ])),
        Icon(Icons.chevron_right_rounded, color: d.muted),
      ]),
    ));
  }
}
