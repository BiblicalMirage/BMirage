import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'ui.dart';

/// Site address of the website copy for a language (used for PDF links).
String siteBase(String lang) => 'https://biblicalmirage.github.io/BMirage/${lang == 'te' ? '' : '$lang/'}';

/// The one page layout every screen uses: night sky, a pinned bar that fades in
/// a compact title, a large heading block, then the content slivers.
class DCPage extends StatefulWidget {
  final String? eyebrow, title, titleEn, sub, subEn;
  final List<Widget> slivers;
  final List<Widget> actions;
  final Color? accent;
  final ScrollController? controller;
  const DCPage({super.key, this.eyebrow, this.title, this.titleEn, this.sub, this.subEn, required this.slivers, this.actions = const [], this.accent, this.controller});
  @override
  State<DCPage> createState() => _DCPageState();
}

class _DCPageState extends State<DCPage> {
  late final ScrollController _sc = widget.controller ?? ScrollController();
  bool _compact = false;

  @override
  void initState() {
    super.initState();
    _sc.addListener(() { final c = _sc.hasClients && _sc.offset > 90; if (c != _compact) setState(() => _compact = c); });
  }

  @override
  void dispose() { if (widget.controller == null) _sc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = (AppScope.of(context).lang ?? "te");
    final canPop = Navigator.of(context).canPop();
    final w = widget;
    final en = S.ui == 'en';
    final title = en && (w.titleEn ?? '').isNotEmpty ? w.titleEn : w.title;
    final sub = en ? (w.subEn ?? (hasIndic(w.sub) ? null : w.sub)) : w.sub;
    // never repeat the title in the small line above it
    var eyebrow = w.eyebrow;
    if (eyebrow != null && title != null && eyebrow.startsWith(title)) {
      eyebrow = eyebrow.substring(title.length).replaceFirst(RegExp(r'^\s*·\s*'), '').trim();
      if (eyebrow.isEmpty) eyebrow = null;
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarField(child: CustomScrollView(controller: _sc, slivers: [
        SliverAppBar(
          pinned: true, automaticallyImplyLeading: false, toolbarHeight: 56,
          backgroundColor: _compact ? d.bg.withValues(alpha: .94) : Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: _compact ? Border(bottom: BorderSide(color: d.line)) : null,
          leading: canPop ? IconButton(tooltip: MaterialLocalizations.of(context).backButtonTooltip, icon: Icon(Icons.arrow_back_rounded, color: d.ink), onPressed: () => Navigator.of(context).maybePop()) : null,
          titleSpacing: canPop ? 0 : 20,
          title: AnimatedOpacity(
            opacity: _compact || title == null ? 1 : 0, duration: const Duration(milliseconds: 180),
            child: title == null && !canPop
                ? Row(children: [const StarMark(size: 32), const SizedBox(width: 10), Text('Biblical Mirage', style: T.title(context, regional: false, lang: lang, size: 19))])
                : Text(title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: T.title(context, regional: hasIndic(title), lang: lang, size: 18)),
          ),
          actions: [...w.actions, const SizedBox(width: 6)],
        ),
        if (title != null) SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
          sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (eyebrow != null) ...[Eyebrow(eyebrow, color: w.accent), const SizedBox(height: 10)],
            Text(title, style: T.display(context, regional: hasIndic(title), lang: lang, size: 34)),
            if (!en && w.titleEn != null && w.titleEn!.isNotEmpty && w.titleEn != title && AppScope.of(context).alsoEnglish) ...[
              const SizedBox(height: 4),
              Text(w.titleEn!, style: T.title(context, regional: false, lang: lang, size: 19, color: d.muted)),
            ],
            if (sub != null && sub.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(sub, style: T.body(context, regional: hasIndic(sub), lang: lang, size: 15, color: d.muted)),
            ],
          ])),
        ),
        ...w.slivers,
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ])),
    );
  }
}

/// Small rounded label with an icon, in a jewel colour.
class Badge2 extends StatelessWidget {
  final String text; final Color color; final IconData? icon; final Widget? leading;
  const Badge2(this.text, {super.key, required this.color, this.icon, this.leading});
  @override
  Widget build(BuildContext context) {
    final lang = (AppScope.of(context).lang ?? "te");
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: color.withValues(alpha: .13), border: Border.all(color: color.withValues(alpha: .4))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (leading != null) ...[leading!, const SizedBox(width: 5)] else if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 5)],
        Flexible(child: Text(text, style: T.label(context, lang: lang, size: 12.5, color: DC.of(context).ink, w: 650), maxLines: 1, overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}

/// Verse text block: a quiet panel with a gold rule, for quoted scripture.
class VerseBlock extends StatelessWidget {
  final String? r, en; final String? label;
  const VerseBlock({super.key, this.r, this.en, this.label});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = (AppScope.of(context).lang ?? "te");
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(color: d.surface2.withValues(alpha: d.dark ? .55 : .7), borderRadius: BorderRadius.circular(14), border: Border(left: BorderSide(color: d.gold, width: 3))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (label != null) ...[Text(label!, style: T.label(context, lang: lang, size: 12.5, color: d.gold, w: 700)), const SizedBox(height: 6)],
        Bi(r: r, en: en, gap: 8, style: (reg) => T.body(context, regional: reg, lang: lang, size: 15)),
      ]),
    );
  }
}

/// Filled gold action button (high contrast in both themes).
class GoldButton extends StatelessWidget {
  final String text; final IconData icon; final VoidCallback onPressed;
  const GoldButton({super.key, required this.text, required this.icon, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = (AppScope.of(context).lang ?? "te");
    return FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: DC.goldFill, foregroundColor: d.onGold, minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 20), shape: const StadiumBorder()),
      onPressed: onPressed, icon: Icon(icon, size: 18),
      label: Text(text, style: T.label(context, lang: lang, size: 14.5, color: d.onGold, w: 700), overflow: TextOverflow.ellipsis),
    );
  }
}

/// Outlined secondary button.
class LineButton extends StatelessWidget {
  final String text; final IconData icon; final VoidCallback? onPressed;
  const LineButton({super.key, required this.text, required this.icon, this.onPressed});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = (AppScope.of(context).lang ?? "te");
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(foregroundColor: d.ink, side: BorderSide(color: d.line), minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 18), shape: const StadiumBorder()),
      onPressed: onPressed, icon: Icon(icon, size: 18, color: d.gold),
      label: Text(text, style: T.label(context, lang: lang, size: 14, w: 620), overflow: TextOverflow.ellipsis),
    );
  }
}

/// A list entry card used by every index screen.
class EntryCard extends StatelessWidget {
  final Color color; final String? lead; final IconData? icon; final String? r, en, sub, subEn, meta; final VoidCallback onTap; final int subLines;
  const EntryCard({super.key, required this.color, this.lead, this.icon, this.r, this.en, this.sub, this.subEn, this.meta, required this.onTap, this.subLines = 2});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = (AppScope.of(context).lang ?? "te");
    final sub = S.ui == 'en' ? (subEn ?? (hasIndic(this.sub) ? null : this.sub)) : this.sub;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(tint: color, onTap: onTap, padding: const EdgeInsets.fromLTRB(16, 14, 14, 14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 44, height: 44, alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: d.surface, border: Border.all(color: color.withValues(alpha: .55))),
          child: icon != null ? Icon(icon, color: color, size: 22) : Text(lead ?? '', style: lead != null && lead!.length <= 3 && RegExp(r'^\d+$').hasMatch(lead!)
              ? T.title(context, regional: false, lang: lang, size: 19, color: color) : const TextStyle(fontSize: 20, fontFamilyFallback: Fonts.emoji)),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (meta != null) ...[Text(meta!, style: T.label(context, lang: lang, size: 12, color: color, w: 650), maxLines: 1, overflow: TextOverflow.ellipsis), const SizedBox(height: 4)],
          Bi(r: r, en: en, maxLines: 3, gap: 2, style: (reg) => T.title(context, regional: reg, lang: lang, size: 18),
              enStyle: T.body(context, regional: false, lang: lang, size: 14.5, w: 560)),
          if (sub != null && sub.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(sub, maxLines: subLines, overflow: TextOverflow.ellipsis, style: T.body(context, regional: hasIndic(sub), lang: lang, size: 13.5, color: d.muted)),
          ],
        ])),
        const SizedBox(width: 6),
        Padding(padding: const EdgeInsets.only(top: 12), child: Icon(Icons.chevron_right_rounded, color: d.muted)),
      ])),
    );
  }
}

/// Section heading inside a page.
class SectionHead extends StatelessWidget {
  final String text; final Color? color;
  const SectionHead(this.text, {super.key, this.color});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(0, 18, 0, 12), child: Eyebrow(text, color: color));
}

void push(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));
