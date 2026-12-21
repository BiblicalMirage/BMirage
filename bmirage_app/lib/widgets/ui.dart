import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';

// ───────────────────────── background ─────────────────────────

/// Desert Cult night sky: soft colour glows, slowly turning eight-point stars and rising gold dust.
class StarField extends StatefulWidget {
  final Widget child;
  const StarField({super.key, required this.child});
  @override
  State<StarField> createState() => _StarFieldState();
}

class _StarFieldState extends State<StarField> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 60));
  final _rnd = math.Random(7);
  late final List<List<double>> _stars = List.generate(7, (_) => [_rnd.nextDouble(), _rnd.nextDouble(), 50 + _rnd.nextDouble() * 110, _rnd.nextDouble() * 6]);
  late final List<List<double>> _dust = List.generate(46, (_) => [_rnd.nextDouble(), _rnd.nextDouble(), .6 + _rnd.nextDouble() * 1.6, .3 + _rnd.nextDouble(), _rnd.nextDouble() * 6]);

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
      Positioned.fill(child: RepaintBoundary(child: AnimatedBuilder(animation: _c, builder: (_, _) => CustomPaint(painter: _SkyPainter(_c.value, _stars, _dust, d))))),
      widget.child,
    ]);
  }
}

class _SkyPainter extends CustomPainter {
  final double t; final List<List<double>> stars, dust; final DC d;
  _SkyPainter(this.t, this.stars, this.dust, this.d);
  @override
  void paint(Canvas c, Size s) {
    final line = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = d.starLine;
    for (final st in stars) {
      final r = st[2];
      final y = ((st[1] + t * .08) % 1.2 - .1) * s.height;
      c.save(); c.translate(st[0] * s.width, y); c.rotate(st[3] + t * math.pi * .25);
      for (var k = 0; k < 2; k++) { c.rotate(math.pi / 4 * k); c.drawRect(Rect.fromCenter(center: Offset.zero, width: r, height: r), line); }
      c.drawCircle(Offset.zero, r * .72, line);
      c.restore();
    }
    final dot = Paint();
    for (final p in dust) {
      final y = ((p[1] - t * p[3] * 2) % 1.0) * s.height;
      final a = (.22 + .22 * math.sin(p[4] + t * 40)).clamp(0.0, 1.0);
      dot.color = d.dust.withValues(alpha: d.dark ? a : a * .7);
      c.drawCircle(Offset(p[0] * s.width, y), p[2], dot);
    }
  }
  @override
  bool shouldRepaint(_SkyPainter o) => o.t != t || o.d != d;
}

// ───────────────────────── brand ─────────────────────────

/// The Desert Cult eight-point star with a gold centre.
class StarMark extends StatelessWidget {
  final double size; final Color? color;
  const StarMark({super.key, this.size = 26, this.color});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _MarkPainter(color ?? DC.of(context).gold));
}

class _MarkPainter extends CustomPainter {
  final Color col; _MarkPainter(this.col);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = s.width * .06..color = col;
    final r = Rect.fromCenter(center: s.center(Offset.zero), width: s.width * .56, height: s.width * .56);
    c.drawRect(r, p);
    c.save(); c.translate(s.width / 2, s.height / 2); c.rotate(math.pi / 4); c.translate(-s.width / 2, -s.height / 2); c.drawRect(r, p); c.restore();
    c.drawCircle(s.center(Offset.zero), s.width * .09, Paint()..color = col);
  }
  @override
  bool shouldRepaint(_MarkPainter o) => o.col != col;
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
