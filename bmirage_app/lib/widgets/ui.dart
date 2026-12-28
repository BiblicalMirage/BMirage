import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'share.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';

// ───────────────────────── background ─────────────────────────

/// Night sky behind every screen: softly twinkling stars. Every motion loops seamlessly over one turn of the controller.
class StarField extends StatefulWidget {
  final Widget child;
  const StarField({super.key, required this.child});
  @override
  State<StarField> createState() => _StarFieldState();
}

class _StarFieldState extends State<StarField> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 60));
  final _rnd = math.Random(7);
  // stars: x, y, size, phase, twinkle speed
  late final List<List<double>> _stars = List.generate(40, (_) => [_rnd.nextDouble(), _rnd.nextDouble(), .7 + _rnd.nextDouble() * 1.6, _rnd.nextDouble() * 6.3, 3.0 + _rnd.nextInt(6)]);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) { _c.stop(); } else if (!_c.isAnimating) { _c.repeat(); }
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    return Stack(children: [
      Positioned.fill(child: ColoredBox(color: d.bg)),
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(-.8, -.9), radius: 1.2, colors: [d.glowA, d.bg.withValues(alpha: 0)])))),
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(.9, .9), radius: 1.1, colors: [d.glowB, d.bg.withValues(alpha: 0)])))),
      Positioned.fill(child: RepaintBoundary(child: AnimatedBuilder(animation: _c, builder: (_, _) => CustomPaint(painter: _SkyPainter(_c.value, _stars, d))))),
      widget.child,
    ]);
  }
}

class _SkyPainter extends CustomPainter {
  final double t; final List<List<double>> stars; final DC d;
  _SkyPainter(this.t, this.stars, this.d);
  static const tau = math.pi * 2;

  @override
  void paint(Canvas c, Size s) {
    final light = d.dark ? const Color(0xFFFFF1C7) : d.gold;
    // twinkling stars; the brightest flash a four-point glint
    for (final st in stars) {
      final v = .5 + .5 * math.sin(t * tau * st[4] + st[3]);
      final ctr = Offset(st[0] * s.width, st[1] * s.height);
      final r = st[2];
      c.drawCircle(ctr, r, Paint()..color = light.withValues(alpha: (d.dark ? .25 : .18) + (d.dark ? .6 : .35) * v));
      if (r > 1.8 && v > .75) {
        final g = (v - .75) * 4, len = r * 5 * g;
        final p = Paint()..strokeWidth = .9..color = light.withValues(alpha: .8 * g);
        c.drawLine(ctr - Offset(len, 0), ctr + Offset(len, 0), p);
        c.drawLine(ctr - Offset(0, len), ctr + Offset(0, len), p);
      }
    }
  }
  @override
  bool shouldRepaint(_SkyPainter o) => o.t != t || o.d != d;
}

/// A desert tent, the app's sign for a marriage (the couple's shared tent).
class TentIcon extends StatelessWidget {
  final double size; final Color color;
  const TentIcon({super.key, this.size = 14, required this.color});
  static void draw(Canvas c, Offset o, double s, Color col) {
    final w = s, h = s * .78, base = o.dy + h * .5, top = o.dy - h * .5;
    c.drawLine(Offset(o.dx, top), Offset(o.dx, top - s * .16), Paint()..strokeWidth = s * .09..strokeCap = StrokeCap.round..color = col);
    c.drawPath(Path()..moveTo(o.dx, top)..lineTo(o.dx + w * .55, base)..lineTo(o.dx - w * .55, base)..close(), Paint()..color = col);
    c.drawPath(Path()..moveTo(o.dx, top + h * .38)..lineTo(o.dx + w * .17, base)..lineTo(o.dx - w * .17, base)..close(),
        Paint()..color = Colors.black.withValues(alpha: .38));
    c.drawLine(Offset(o.dx - w * .62, base), Offset(o.dx + w * .62, base), Paint()..strokeWidth = s * .08..strokeCap = StrokeCap.round..color = col);
  }
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: CustomPaint(painter: _TentPainter(color)));
}

class _TentPainter extends CustomPainter {
  final Color color;
  _TentPainter(this.color);
  @override
  void paint(Canvas c, Size s) => TentIcon.draw(c, Offset(s.width / 2, s.height * .56), s.width * .9, color);
  @override
  bool shouldRepaint(_TentPainter o) => o.color != color;
}

// ───────────────────────── brand ─────────────────────────

/// The Desert Cult eight-point star with a gold centre.
/// The app's picture (the BMirage icon) in a round gold-ringed frame, used as the brand mark.
class StarMark extends StatelessWidget {
  final double size; final Color? color;
  const StarMark({super.key, this.size = 26, this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color ?? DC.of(context).gold, width: size >= 30 ? 1.6 : 1.2)),
    padding: const EdgeInsets.all(1.2),
    child: ClipOval(child: Image.asset('assets/icon.jpg', fit: BoxFit.cover, cacheWidth: (size * 3).round(), semanticLabel: 'Biblical Mirage')),
  );
}

// ───────────────────────── surfaces ─────────────────────────

/// Glass panel with a thin gold edge (Desert Cult "blk").
class GlassCard extends StatelessWidget {
  final Widget child; final EdgeInsets padding; final VoidCallback? onTap; final Color? tint; final double radius;
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap, this.tint, this.radius = 20});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    final t = tint;
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: t != null ? t.withValues(alpha: .45) : d.line),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: t != null
              ? [Color.alphaBlend(t.withValues(alpha: d.dark ? .20 : .13), d.surface), d.surface]
              : [d.surface, Color.alphaBlend(d.surface2.withValues(alpha: .5), d.surface)]),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: d.dark ? .35 : .07), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: InkWell(borderRadius: BorderRadius.circular(radius), onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// "── EYEBROW" label. Letter-spaced mono caps for Latin text; Indian scripts get the
/// plain UI face (spacing them out breaks the letters).
class Eyebrow extends StatelessWidget {
  final String text; final Color? color;
  const Eyebrow(this.text, {super.key, this.color});
  @override
  Widget build(BuildContext context) {
    final lang = (AppScope.of(context).lang ?? "te");
    final col = color ?? DC.of(context).gold;
    final indic = hasIndic(text);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 22, height: 1, color: col), const SizedBox(width: 10),
      Flexible(child: Text(indic ? text : text.toUpperCase(), maxLines: 2,
          style: indic ? T.label(context, lang: lang, size: 13, color: col, w: 650) : T.eyebrow(context, lang: lang, color: col))),
    ]);
  }
}

/// The text to show for the chosen language: English when English is chosen, else the regional one.
String pick(dynamic r, dynamic en) { final a = '${r ?? ''}', b = '${en ?? ''}'; return S.ui == 'en' ? (b.isNotEmpty ? b : a) : (a.isNotEmpty ? a : b); }

final _indicRe = RegExp(r'[\u0900-\u0DFF]');

/// True when the text contains Devanagari, Tamil, Telugu or Kannada letters.
bool hasIndic(String? s) => s != null && _indicRe.hasMatch(s);

// ───────────────────────── text ─────────────────────────

/// Shows a regional and/or English string according to the reading mode.
class Bi extends StatelessWidget {
  final String? r, en; final TextStyle Function(bool regional) style; final TextStyle? enStyle; final int? maxLines; final double gap; final TextAlign align;
  const Bi({super.key, this.r, this.en, required this.style, this.enStyle, this.maxLines, this.gap = 4, this.align = TextAlign.start});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final hasR = (r ?? '').trim().isNotEmpty, hasE = (en ?? '').trim().isNotEmpty;
    var showR = s.showRegional && hasR, showE = s.showEnglish && hasE;
    if (!showR && !showE) { showR = hasR; showE = !hasR && hasE; }
    final both = showR && showE;
    return Column(crossAxisAlignment: align == TextAlign.center ? CrossAxisAlignment.center : CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      if (showR) Text(r!, style: style(hasIndic(r)), maxLines: maxLines, overflow: maxLines != null ? TextOverflow.ellipsis : null, textAlign: align),
      if (both) SizedBox(height: gap),
      if (showE) Text(en!, style: both ? (enStyle ?? style(false)).copyWith(color: DC.of(context).muted) : style(false), maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null, textAlign: align),
    ]);
  }
}

// ───────────────────────── verses ─────────────────────────

/// A Bible reference chip. Tap → sheet with the verse links (Bible Gateway + Sajeeva Vahini).
class RefChip extends StatelessWidget {
  final String refText;
  const RefChip(this.refText, {super.key});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = (AppScope.of(context).lang ?? "te");
    return Semantics(button: true, label: refText, child: InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: () => showRefSheet(context, refText),
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: d.gold.withValues(alpha: .5)), color: d.gold.withValues(alpha: .08)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.menu_book_rounded, size: 15, color: d.gold), const SizedBox(width: 6),
          Text(refText, style: T.label(context, lang: lang, size: 13, color: d.ink)),
        ]),
      ),
    ));
  }
}

Future<void> openUrl(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

void showRefSheet(BuildContext context, String ref) {
  final lang = (AppScope.read(context).lang ?? "te");
  final d = DC.of(context);
  final reg = BibleLinks.regional(ref, lang);
  showModalBottomSheet(context: context, builder: (c) => SafeArea(child: Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(ref, style: T.title(c, regional: false, lang: lang, size: 24)),
      const SizedBox(height: 4),
      Text(S.r(lang, 'checkBible'), style: T.body(c, regional: true, lang: lang, size: 14, color: d.muted)),
      const SizedBox(height: 16),
      if (reg != null) _LinkTile(icon: Icons.translate_rounded, title: 'Sajeeva Vahini', sub: S.native[lang]!, onTap: () => openUrl(reg)),
      _LinkTile(icon: Icons.public_rounded, title: 'Bible Gateway', sub: 'English · KJV', onTap: () => openUrl(BibleLinks.gateway(ref))),
      ShareRow(text: () => '$ref\n${reg == null ? '' : '$reg\n'}${BibleLinks.gateway(ref)}'),
    ]),
  )));
}

class _LinkTile extends StatelessWidget {
  final IconData icon; final String title, sub; final VoidCallback onTap;
  const _LinkTile({required this.icon, required this.title, required this.sub, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = (AppScope.of(context).lang ?? "te");
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(onTap: onTap, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), child: Row(children: [
      Icon(icon, color: d.gold), const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: T.label(context, lang: lang, size: 15.5, w: 650)),
        Text(sub, style: T.label(context, lang: lang, size: 13, color: d.muted, w: 450)),
      ])),
      Icon(Icons.open_in_new_rounded, size: 18, color: d.muted),
    ])));
  }
}

// ───────────────────────── misc ─────────────────────────

/// FutureBuilder with a calm loading state and a readable error.
class Loader<R> extends StatelessWidget {
  final Future<R> future; final Widget Function(BuildContext, R) builder;
  const Loader({super.key, required this.future, required this.builder});
  @override
  Widget build(BuildContext context) => FutureBuilder<R>(future: future, builder: (c, s) {
    if (s.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('${s.error}', style: TextStyle(color: DC.of(c).ruby))));
    if (!s.hasData) return Center(child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.4, color: DC.of(c).gold)));
    return builder(c, s.data as R);
  });
}

/// Parse a "#rrggbb" colour from the data, deepened/brightened to stay readable on the theme.
Color dataColor(BuildContext c, String? hex, {Color? fallback}) => dataColorFor(DC.of(c), hex, fallback: fallback);

/// Pure version of [dataColor]: keeps the hue, then moves lightness until the colour
/// reads at >= 4.7:1 on every card it can sit on (tested in test/contrast_test.dart).
Color dataColorFor(DC d, String? hex, {Color? fallback}) {
  if (hex == null || !hex.startsWith('#') || hex.length != 7) return fallback ?? d.gold;
  final base = Color(int.parse(hex.substring(1), radix: 16) | 0xFF000000);
  var hsl = HSLColor.fromColor(base);
  hsl = d.dark ? hsl.withLightness(hsl.lightness.clamp(.62, .74)).withSaturation((hsl.saturation * 1.1).clamp(.45, .85))
      : hsl.withLightness(hsl.lightness.clamp(.26, .34));
  for (var i = 0; i < 40 && !readableOnTint(d, hsl.toColor()); i++) {
    hsl = hsl.withLightness((hsl.lightness + (d.dark ? .015 : -.015)).clamp(0.0, 1.0));
  }
  return hsl.toColor();
}

double contrastRatio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
}

/// The backgrounds a coloured label can sit on when its own colour tints the card.
List<Color> tintGrounds(DC d, Color c) {
  final tinted = Color.alphaBlend(c.withValues(alpha: d.dark ? .20 : .13), d.surface);
  return [d.surface, d.surface2, tinted, Color.alphaBlend(d.surface2.withValues(alpha: d.dark ? .55 : .7), tinted),
    Color.alphaBlend(c.withValues(alpha: .18), d.surface)];
}

bool readableOnTint(DC d, Color c) => tintGrounds(d, c).every((g) => contrastRatio(c, g) >= 4.7);
