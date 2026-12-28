import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Cartoon "story mode" for a question: full scenes that act out what the voice says, part by
/// part (hook, passage 1, passage 2, why, question), with almost no words on screen: only
/// numbers and "?", so one drawing serves every language. Drawn in code: no files.
///
/// [part] is the script part being read (0–4; -1 before the voice starts, 99 after it ends),
/// [s] the seconds since that part began and [dur] its expected length in seconds, so each
/// scene's moves spread over the sentence being spoken.
bool hasStory(String? id) => _stories.containsKey(id);

typedef _Scene = void Function(_Pen p, int part, double u, double s);

final Map<String, _Scene> _stories = {
  'creation_01': _lightWithoutSun,
  'early_genesis_09': _twoOrSeven,
};

class StoryPainter extends CustomPainter {
  final String id; final int part; final double s, dur, clock;
  final Color ink, gold, ruby, blue, green;
  StoryPainter({required this.id, required this.part, required this.s, required this.dur, required this.clock,
    required this.ink, required this.gold, required this.ruby, required this.blue, required this.green});

  @override
  void paint(Canvas canvas, Size size) {
    final scene = _stories[id];
    if (scene == null) return;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)));
    final p = _Pen(canvas, size, clock, ink, gold, ruby, blue, green);
    final pt = part < 0 ? 0 : part > 4 ? 4 : part;
    final u = part < 0 ? 0.0 : part > 4 ? 1.0 : (s / math.max(dur, .5)).clamp(0.0, 1.0);
    scene(p, pt, u, part > 4 ? 60 : math.max(s, 0));
    canvas.restore();
  }

  @override
  bool shouldRepaint(StoryPainter o) => o.part != part || o.s != s || o.clock != clock || o.id != id || o.dur != dur;
}

// ───────────────────────── Genesis 1: light before the sun ─────────────────────────

void _lightWithoutSun(_Pen p, int part, double u, double s) {
  final slot = Offset(p.w * .72, p.h * .3); // where the sun should be
  final sunR = p.w * .09;
  switch (part) {
    case 0: // the first days: no sun, yet days roll by
      final day = p.inn(u, .25, .4) * (.5 - .5 * math.cos((s - 2) * 2 * math.pi / 3.2)).clamp(0.0, 1.0);
      p.sky(day);
      p.stars(1 - day);
      p.emptySun(slot, sunR, p.inn(u, .15, .35), q: true);
      p.hills(day);
      p.figure(Offset(p.w * .3, p.h * .78), p.h * .2, pose: 'look', day: day);
      p.counter(0, 0, show: p.inn(u, .45, .6));
    case 1: // day one: light, then evening and morning three times
      final burst = p.inn(u, .04, .22);
      final cycles = p.inn(u, .25, .95, Curves.linear) * 3; // 0 → 3 days
      final inCycle = cycles - cycles.floor();
      final day = burst < 1 ? burst : (cycles >= 3 ? 1.0 : .5 + .5 * math.cos(inCycle * 2 * math.pi));
      p.sky(day);
      p.stars(1 - day);
      if (burst > 0 && burst < 1 || u < .3) p.burst(Offset(p.w * .5, p.h * .35), burst, u < .3 ? 1 - p.inn(u, .22, .3) : 0);
      p.emptySun(slot, sunR, 1, q: false);
      p.hills(day);
      p.figure(Offset(p.w * .3, p.h * .78), p.h * .2, pose: day > .5 ? 'wave' : 'look', day: day);
      final lit = burst < 1 ? 0 : math.min(3, (cycles + .5).floor());
      p.counter(lit, 0, show: 1, pop: cycles - cycles.floor());
    case 2: // day four: sun, moon and stars are made only now
      p.sky(1);
      final drop = p.inn(u, .15, .5, Curves.bounceOut);
      final moon = p.inn(u, .45, .7);
      final stars = p.inn(u, .6, .9);
      p.emptySun(slot, sunR, 1 - drop, q: false);
      p.sun(Offset.lerp(Offset(slot.dx, -sunR * 2), slot, drop)!, sunR, glow: drop);
      p.moon(Offset.lerp(Offset(p.w + 40, p.h * .14), Offset(p.w * .24, p.h * .14), moon)!, sunR * .7, moon);
      p.sparkles(stars);
      p.hills(1);
      p.figure(Offset(p.w * .3, p.h * .78), p.h * .2, pose: drop > .5 ? 'point' : 'look', day: 1, at: slot);
      p.counter(3, 4, show: 1, stamp: p.inn(u, .08, .3, Curves.easeOutBack));
    case 3: // day and night come from the earth turning in the sun's light
      p.space();
      final sun = Offset(-p.w * .05, p.h * .38);
      p.sun(sun, p.w * .32, glow: 1, rays: false);
      final e = Offset(p.w * .66, p.h * .38);
      p.earth(e, p.w * .17, s * .25, sun);
      p.beam(sun, e, p.w * .17, p.inn(u, .1, .35));
      final panels = p.inn(u, .5, .75, Curves.easeOutBack);
      if (panels > 0) {
        for (var k = 0; k < 3; k++) {
          p.noSunPanel(Offset(p.w * (.2 + .3 * k), p.h * (.82 + (1 - panels) * .4)), p.w * .12, k + 1, p.inn(u, .6 + k * .08, .72 + k * .08));
        }
      }
    default: // so where did that light come from?
      final day = .55 + .15 * math.sin(s * .8);
      p.sky(day);
      p.stars(.25);
      p.emptySun(slot, sunR, 1, q: false);
      p.hills(day);
      p.bigQuestion(Offset(p.w * .5, p.h * .36), p.h * .22, p.inn(u, .05, .3, Curves.elasticOut), s);
      p.figure(Offset(p.w * .22, p.h * .78), p.h * .2, pose: 'think', day: day);
      p.book(Offset(p.w * .7, p.h * .8), p.w * .2, p.inn(u, .55, .85, Curves.easeOutBack));
  }
}


// ───────────────────────── Noah: two of every kind, or seven? ─────────────────────────

void _twoOrSeven(_Pen p, int part, double u, double s) {
  final ark = Offset(p.w * .7, p.h * .66);
  final door = ark + Offset(-p.w * .1, -p.h * .02);
  final ramp0 = Offset(p.w * .38, p.h * .82);
  switch (part) {
    case 0: // the rain is coming: how many go in?
      p.storm(.25, s, rain: p.inn(u, .2, .5));
      p.sea(s, .62);
      p.land(.45);
      p.ark(ark, p.w * .36, s, door: .3);
      p.ramp(ramp0, door);
      p.figure(Offset(p.w * .34, p.h * .82), p.h * .17, pose: 'wave', day: .6);
      for (var k = 0; k < 5; k++) {
        p.animal(Offset(p.w * (.06 + k * .055), p.h * (.86 + (k % 2) * .03)), p.h * .055, k, s, walk: false);
      }
      p.text('?', Offset(p.w * .17, p.h * .7 + math.sin(s * 3) * 4), p.h * .1, Colors.white, bold: true, shadow: true);
    case 1: // Genesis 6: two by two
      p.storm(.35, s, rain: .3);
      p.sea(s, .62);
      p.land(.45);
      p.ark(ark, p.w * .36, s, door: 1);
      p.ramp(ramp0, door);
      final groups = p.march(ramp0, door, u, s, group: 2, groups: 4, tint: p.gold);
      p.refTag(Offset(p.w * .05, p.h * .05), 'Genesis 6:19-20', p.gold, p.inn(u, 0, .15));
      p.countBadge(Offset(p.w * .82, p.h * .13), '2', p.gold, p.inn(u, .05, .25, Curves.easeOutBack), groups);
    case 2: // Genesis 7: seven by seven, birds by seven
      p.storm(.45, s, rain: .45);
      p.sea(s, .62);
      p.land(.45);
      p.ark(ark, p.w * .36, s, door: 1);
      p.ramp(ramp0, door);
      final groups = p.march(ramp0, door, u, s, group: 7, groups: 2, tint: p.ruby);
      p.birds(Offset(p.w * .1, p.h * .3), door, p.inn(u, .45, .95, Curves.linear), s, 7);
      p.refTag(Offset(p.w * .05, p.h * .05), 'Genesis 7:2-3', p.ruby, p.inn(u, 0, .15));
      p.countBadge(Offset(p.w * .82, p.h * .13), '7', p.ruby, p.inn(u, .05, .25, Curves.easeOutBack), groups);
    case 3: // two or seven? side by side
      p.split(p.gold, p.ruby, p.inn(u, 0, .2));
      final a = p.inn(u, .05, .35, Curves.easeOutBack), b = p.inn(u, .2, .5, Curves.easeOutBack);
      p.countBadge(Offset(p.w * .25, p.h * .17), '2', p.gold, a, 0);
      p.countBadge(Offset(p.w * .75, p.h * .17), '7', p.ruby, b, 0);
      p.refTag(Offset(p.w * .04, p.h * .3), 'Gen 6:19', p.gold, a, small: true);
      p.refTag(Offset(p.w * .54, p.h * .3), 'Gen 7:2', p.ruby, b, small: true);
      p.meadow(Rect.fromLTWH(p.w * .05, p.h * .38, p.w * .4, p.h * .56), a);
      p.meadow(Rect.fromLTWH(p.w * .55, p.h * .38, p.w * .4, p.h * .56), b);
      for (var k = 0; k < 2; k++) {
        p.animal(Offset(p.w * .23, p.h * (.52 + k * .2)), p.h * .09 * a, 0, s, walk: false);
      }
      for (var k = 0; k < 7; k++) {
        p.animal(Offset(p.w * (.65 + (k % 2) * .17) - (k == 6 ? p.w * -.085 : 0), p.h * (.47 + (k ~/ 2) * .12)), p.h * .065 * p.inn(u, .25 + k * .04, .4 + k * .04, Curves.easeOutBack), 0, s, walk: false);
      }
      p.bolt(Offset(p.w * .5, p.h * .55), p.h * .5, p.inn(u, .45, .6), s);
      p.stitch(Offset(p.w * .5, p.h * .08), p.h * .9, p.inn(u, .55, .9));
    default: // so which? count for yourself
      p.storm(.3, s, rain: .5);
      p.sea(s, .7, high: true);
      p.ark(Offset(p.w * .5, p.h * .7 + math.sin(s * 1.4) * 4), p.w * .32, s, door: 0, tilt: math.sin(s * 1.1) * .05);
      p.bigQuestion(Offset(p.w * .5, p.h * .3), p.h * .2, p.inn(u, .05, .3, Curves.elasticOut), s);
      final o = p.inn(u, .2, .4);
      p.countBadge(Offset(p.w * .5, p.h * .3) + Offset(math.cos(s * 1.3), math.sin(s * 1.3)) * p.w * .3, '2', p.gold, o, 0, r: .07);
      p.countBadge(Offset(p.w * .5, p.h * .3) - Offset(math.cos(s * 1.3), math.sin(s * 1.3)) * p.w * .3, '7', p.ruby, o, 0, r: .07);
      p.book(Offset(p.w * .8, p.h * .95), p.w * .18, p.inn(u, .55, .85, Curves.easeOutBack));
  }
}

// ───────────────────────── drawing kit ─────────────────────────

class _Pen {
  final Canvas c; final Size size; final double clock; final Color ink, gold, ruby, blue, green;
  _Pen(this.c, this.size, this.clock, this.ink, this.gold, this.ruby, this.blue, this.green);
  double get w => size.width; double get h => size.height;

  double inn(double u, double a, double b, [Curve cv = Curves.easeOutCubic]) => cv.transform(((u - a) / (b - a)).clamp(0.0, 1.0));
  Paint fill(Color col) => Paint()..color = col;
  Paint line(Color col, [double sw = 3]) => Paint()..style = PaintingStyle.stroke..strokeWidth = sw..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = col;

  static const _night1 = Color(0xFF050816), _night2 = Color(0xFF141B3A);
  static const _day1 = Color(0xFF4F9FE8), _day2 = Color(0xFFBFE4FF);

  void sky(double day) {
    final r = Offset.zero & size;
    c.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color.lerp(_night1, _day1, day)!, Color.lerp(_night2, _day2, day)!]).createShader(r));
  }

  void space() {
    final r = Offset.zero & size;
    c.drawRect(r, Paint()..shader = const RadialGradient(center: Alignment(-.6, -.2), radius: 1.3,
        colors: [Color(0xFF1A1440), Color(0xFF03040C)]).createShader(r));
    stars(1);
  }

  void stars(double a) {
    if (a <= .01) return;
    final rnd = math.Random(7);
    for (var k = 0; k < 70; k++) {
      final x = rnd.nextDouble() * w, y = rnd.nextDouble() * h * .7, r = .6 + rnd.nextDouble() * 1.4;
      final tw = .55 + .45 * math.sin(clock * 2.4 + k);
      c.drawCircle(Offset(x, y), r, fill(Colors.white.withValues(alpha: (a * tw).clamp(0.0, 1.0))));
    }
  }

  /// Stars made on day 4: little crosses that pop in one by one.
  void sparkles(double v) {
    if (v <= 0) return;
    final rnd = math.Random(3);
    for (var k = 0; k < 14; k++) {
      final x = w * (.05 + rnd.nextDouble() * .9), y = h * (.04 + rnd.nextDouble() * .4);
      final a = ((v * 14 - k)).clamp(0.0, 1.0);
      if (a <= 0) continue;
      final r = (3 + rnd.nextDouble() * 4) * (1 + .25 * math.sin(clock * 3 + k));
      final pp = line(Colors.white.withValues(alpha: a), 1.6);
      c.drawLine(Offset(x - r, y), Offset(x + r, y), pp);
      c.drawLine(Offset(x, y - r), Offset(x, y + r), pp);
    }
  }

  void hills(double day) {
    final back = Color.lerp(const Color(0xFF0D1F1A), const Color(0xFF5DAE6B), day)!;
    final front = Color.lerp(const Color(0xFF0A1712), const Color(0xFF3E8E4F), day)!;
    final p1 = Path()..moveTo(0, h * .72)..quadraticBezierTo(w * .25, h * .62, w * .55, h * .7)..quadraticBezierTo(w * .8, h * .76, w, h * .66)..lineTo(w, h)..lineTo(0, h)..close();
    final p2 = Path()..moveTo(0, h * .82)..quadraticBezierTo(w * .4, h * .74, w * .7, h * .83)..quadraticBezierTo(w * .88, h * .88, w, h * .84)..lineTo(w, h)..lineTo(0, h)..close();
    c.drawPath(p1, fill(back));
    c.drawPath(p2, fill(front));
  }

  void sun(Offset o, double r, {double glow = 1, bool rays = true}) {
    c.drawCircle(o, r * 2.2, Paint()..shader = RadialGradient(colors: [const Color(0xFFFFE27A).withValues(alpha: .55 * glow), const Color(0x00FFE27A)])
        .createShader(Rect.fromCircle(center: o, radius: r * 2.2)));
    if (rays) {
      final rp = line(const Color(0xFFFFC93C), r * .14);
      for (var k = 0; k < 12; k++) {
        final a = k * math.pi / 6 + clock * .6;
        final l = r * (1.35 + .12 * math.sin(clock * 4 + k));
        c.drawLine(o + Offset(math.cos(a), math.sin(a)) * r * 1.15, o + Offset(math.cos(a), math.sin(a)) * l, rp);
      }
    }
    c.drawCircle(o, r, Paint()..shader = const RadialGradient(center: Alignment(-.3, -.3), colors: [Color(0xFFFFF4B0), Color(0xFFFFB627)])
        .createShader(Rect.fromCircle(center: o, radius: r)));
  }

  void moon(Offset o, double r, double a) {
    if (a <= 0) return;
    c.saveLayer(Rect.fromCircle(center: o, radius: r * 1.5), Paint()..color = Colors.white.withValues(alpha: a));
    c.drawCircle(o, r, fill(const Color(0xFFF3F1E4)));
    c.drawCircle(o + Offset(r * .45, -r * .2), r * .85, Paint()..blendMode = BlendMode.dstOut);
    c.restore();
  }

  /// The empty place where the sun should be: a dashed ring, with "?" when asked for.
  void emptySun(Offset o, double r, double a, {required bool q}) {
    if (a <= .01) return;
    final pp = line(Colors.white.withValues(alpha: .75 * a), 2.2);
    final pulse = 1 + .06 * math.sin(clock * 3);
    for (var k = 0; k < 16; k++) {
      final a0 = k * math.pi / 8 + clock * .3;
      c.drawArc(Rect.fromCircle(center: o, radius: r * pulse), a0, math.pi / 14, false, pp);
    }
    if (q) text('?', o, r * 1.2, Colors.white.withValues(alpha: .9 * a), bold: true);
  }

  /// A burst of light out of the dark: "let there be light".
  void burst(Offset o, double v, double fade) {
    final a = (v * (1 - fade)).clamp(0.0, 1.0);
    if (a <= 0) return;
    final R = w * (.15 + 1.1 * v);
    c.drawCircle(o, R, Paint()..shader = RadialGradient(colors: [Colors.white.withValues(alpha: a), const Color(0xFFFFF3C4).withValues(alpha: a * .6), const Color(0x00FFFFFF)],
        stops: const [0, .35, 1]).createShader(Rect.fromCircle(center: o, radius: R)));
    final rp = line(Colors.white.withValues(alpha: a * .7), 3);
    for (var k = 0; k < 16; k++) {
      final ang = k * math.pi / 8 + v * 1.2;
      c.drawLine(o + Offset(math.cos(ang), math.sin(ang)) * R * .2, o + Offset(math.cos(ang), math.sin(ang)) * R * .75, rp);
    }
  }

  /// "Day" chips at the top: 1 2 3 (and 4 when the sun comes).
  void counter(int lit, int stampDay, {double show = 1, double pop = 0, double stamp = 0}) {
    if (show <= 0) return;
    final n = stampDay == 4 ? 4 : 3;
    final cw = w * .13, gap = w * .03, total = n * cw + (n - 1) * gap;
    var x = (w - total) / 2;
    final y = h * .05 + (1 - show) * -40;
    for (var k = 1; k <= n; k++) {
      final on = k <= lit || (k == 4 && stamp > 0);
      final sc = k == 4 ? .5 + .5 * stamp : (on && k == lit ? 1 + .12 * math.sin(pop * math.pi) : 1.0);
      final r = Rect.fromCenter(center: Offset(x + cw / 2, y + cw * .4), width: cw * sc, height: cw * .8 * sc);
      final col = k == 4 ? gold : Colors.white;
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(cw * .2)), fill((on ? col : Colors.black).withValues(alpha: on ? .92 : .25)));
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(cw * .2)), line(col.withValues(alpha: .8), 1.6));
      text('$k', r.center, cw * .5 * sc, on ? const Color(0xFF14203A) : col.withValues(alpha: .7), bold: true);
      x += cw + gap;
    }
  }

  /// A stick figure standing on the hills; poses: look (up at the sky), wave, point, think.
  void figure(Offset feet, double s, {required String pose, double day = 1, Offset? at}) {
    final col = Color.lerp(Colors.white, const Color(0xFF1B2440), day.clamp(0.0, 1.0))!;
    final pp = line(col, s * .045);
    final hip = feet - Offset(0, s * .45), neck = feet - Offset(0, s * .85);
    final head = neck - Offset(0, s * .11);
    final step = math.sin(clock * 2) * s * .02;
    c.drawLine(hip, feet + Offset(-s * .14 + step, 0), pp);
    c.drawLine(hip, feet + Offset(s * .14 - step, 0), pp);
    c.drawLine(hip, neck, pp);
    c.drawCircle(head, s * .1, pp);
    final sh = neck + Offset(0, s * .06);
    Offset arm(double ang, double len) => sh + Offset(math.cos(ang), math.sin(ang)) * len;
    final wv = math.sin(clock * 6) * .35;
    switch (pose) {
      case 'wave':
        c.drawLine(sh, arm(-1.2 + wv, s * .32), pp); c.drawLine(sh, arm(2.3, s * .3), pp);
      case 'point':
        final tgt = at ?? Offset(w, 0);
        final ang = math.atan2(tgt.dy - sh.dy, tgt.dx - sh.dx);
        c.drawLine(sh, arm(ang, s * .36), pp); c.drawLine(sh, arm(2.2, s * .3), pp);
      case 'think':
        final el = arm(-.2, s * .2);
        c.drawLine(sh, el, pp); c.drawLine(el, head + Offset(s * .1, s * .02), pp);
        c.drawLine(sh, arm(2.3, s * .3), pp);
        text('?', head + Offset(s * .28, -s * .22 + math.sin(clock * 3) * 3), s * .22, col, bold: true);
      default: // look up
        c.drawLine(sh, arm(-1.0, s * .3), pp); c.drawLine(sh, arm(2.4, s * .3), pp);
    }
  }

  /// The earth turning: continents slide across, the side away from the sun is night.
  void earth(Offset o, double r, double turn, Offset sun) {
    final rr = Rect.fromCircle(center: o, radius: r);
    c.drawCircle(o, r * 1.12, fill(const Color(0xFF5BA8FF).withValues(alpha: .18)));
    c.save();
    c.clipPath(Path()..addOval(rr));
    c.drawCircle(o, r, Paint()..shader = const RadialGradient(colors: [Color(0xFF3F8FE0), Color(0xFF1E4F9A)]).createShader(rr));
    final land = fill(const Color(0xFF4CAF62));
    final shift = (turn % 1) * r * 4;
    for (var k = -1; k < 3; k++) {
      final x = o.dx - r * 2 + k * r * 2 + shift;
      c.drawOval(Rect.fromCenter(center: Offset(x, o.dy - r * .35), width: r * .9, height: r * .55), land);
      c.drawOval(Rect.fromCenter(center: Offset(x + r * .5, o.dy + r * .3), width: r * .55, height: r * .75), land);
      c.drawOval(Rect.fromCenter(center: Offset(x + r * 1.1, o.dy - r * .05), width: r * .4, height: r * .35), land);
    }
    // night side, away from the sun
    final dir = (o - sun); final n = dir / dir.distance;
    c.drawRect(rr, Paint()..shader = LinearGradient(begin: Alignment(-n.dx, -n.dy), end: Alignment(n.dx, n.dy),
        colors: const [Color(0x00000000), Color(0x00000000), Color(0xD0020614)], stops: const [0, .48, .62]).createShader(rr));
    c.restore();
  }

  /// Sunlight streaming to the earth.
  void beam(Offset sun, Offset e, double r, double a) {
    if (a <= 0) return;
    final path = Path()..moveTo(sun.dx, sun.dy - r * 2)..lineTo(e.dx, e.dy - r)..lineTo(e.dx, e.dy + r)..lineTo(sun.dx, sun.dy + r * 2)..close();
    c.drawPath(path, Paint()..shader = LinearGradient(colors: [const Color(0xFFFFE27A).withValues(alpha: .28 * a), const Color(0x00FFE27A)])
        .createShader(Rect.fromPoints(sun, e)));
  }

  /// Day 1, 2, 3 cards with the sun crossed out.
  void noSunPanel(Offset o, double r, int day, double cross) {
    final rect = Rect.fromCenter(center: o, width: r * 2.1, height: r * 2.3);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(r * .3));
    c.drawRRect(rr, fill(const Color(0xFF14203A).withValues(alpha: .9)));
    c.drawRRect(rr, line(Colors.white.withValues(alpha: .6), 1.6));
    text('$day', Offset(o.dx, rect.top + r * .42), r * .5, Colors.white, bold: true);
    final so = Offset(o.dx, o.dy + r * .3);
    sun(so, r * .4, glow: .4);
    if (cross > 0) {
      final pp = line(ruby, r * .16);
      final d = r * .7;
      c.drawLine(so + Offset(-d, -d), so + Offset(-d, -d) + Offset(d * 2, d * 2) * cross, pp);
    }
  }

  void bigQuestion(Offset o, double sz, double v, double s) {
    if (v <= 0) return;
    c.save();
    c.translate(o.dx, o.dy + math.sin(s * 2.2) * 6);
    c.rotate(math.sin(s * 1.5) * .08);
    c.scale(v);
    c.drawCircle(Offset.zero, sz * .75, Paint()..shader = RadialGradient(colors: [gold.withValues(alpha: .45), gold.withValues(alpha: 0)])
        .createShader(Rect.fromCircle(center: Offset.zero, radius: sz * .75)));
    text('?', Offset.zero, sz, gold, bold: true, shadow: true);
    c.restore();
  }

  /// An open Bible rising with a glow: "see for yourself".
  void book(Offset o, double bw, double v) {
    if (v <= 0) return;
    c.save();
    c.translate(o.dx, o.dy + (1 - v) * 60);
    c.scale(v.clamp(0.0, 1.2));
    c.drawCircle(Offset(0, -bw * .1), bw * .8, Paint()..shader = RadialGradient(colors: [gold.withValues(alpha: .5), gold.withValues(alpha: 0)])
        .createShader(Rect.fromCircle(center: Offset(0, -bw * .1), radius: bw * .8)));
    final hgt = bw * .55;
    for (final side in [-1.0, 1.0]) {
      final pg = Path()..moveTo(0, 0)..quadraticBezierTo(side * bw * .25, -hgt * .18, side * bw * .5, -hgt * .05)
        ..lineTo(side * bw * .5, -hgt)..quadraticBezierTo(side * bw * .25, -hgt * 1.12, 0, -hgt * .95)..close();
      c.drawPath(pg, fill(const Color(0xFFFBF6E8)));
      c.drawPath(pg, line(const Color(0xFF8A6A2F), 1.6));
      for (var k = 1; k <= 4; k++) {
        final y = -hgt * (.2 + k * .15);
        c.drawLine(Offset(side * bw * .08, y), Offset(side * bw * .42, y + hgt * .03), line(const Color(0xFFB9A57A), 1.2));
      }
    }
    c.drawLine(Offset.zero, Offset(0, -hgt * .95), line(const Color(0xFF8A6A2F), 1.8));
    c.restore();
  }


  // ── flood kit ──
  void storm(double dark, double s, {double rain = 0}) {
    final r = Offset.zero & size;
    c.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color.lerp(const Color(0xFF5E7C9C), const Color(0xFF1B2638), dark)!, Color.lerp(const Color(0xFFA9C2D6), const Color(0xFF3B4C63), dark)!]).createShader(r));
    final flash = math.max(0.0, math.sin(s * 1.7) - .97) * 30;
    if (flash > 0) c.drawRect(r, fill(Colors.white.withValues(alpha: (flash * .25).clamp(0.0, .35))));
    for (var k = 0; k < 5; k++) {
      final x = ((k * .27 + s * .015 * (1 + k % 3)) % 1.3 - .15) * w, y = h * (.06 + (k % 3) * .07);
      final cp = fill(Color.lerp(const Color(0xFFE8EEF4), const Color(0xFF55657A), dark)!.withValues(alpha: .9));
      for (final o in [Offset.zero, Offset(w * .06, -h * .025), Offset(w * .12, 0), Offset(w * .05, h * .015)]) {
        c.drawCircle(Offset(x, y) + o, w * .055, cp);
      }
    }
    if (rain > 0) {
      final rp = line(Colors.white.withValues(alpha: .45 * rain), 1.3);
      final rnd = math.Random(11);
      for (var k = 0; k < (90 * rain).round(); k++) {
        final x0 = rnd.nextDouble() * w, sp = .8 + rnd.nextDouble() * .6;
        final y = ((rnd.nextDouble() + s * sp * 1.3) % 1) * h;
        c.drawLine(Offset(x0 - y * .08, y), Offset(x0 - y * .08 - 3, y + 11), rp);
      }
    }
  }

  void sea(double s, double level, {bool high = false}) {
    final y0 = h * (high ? level - .05 : level + .2);
    final path = Path()..moveTo(0, h)..lineTo(0, y0);
    for (var x = 0.0; x <= w; x += 6) {
      path.lineTo(x, y0 + math.sin(x / w * 9 + s * 2.2) * 5 + math.sin(x / w * 23 - s * 3) * 2);
    }
    path..lineTo(w, h)..close();
    c.drawPath(path, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF2F6FA8), Color(0xFF123A63)]).createShader(Rect.fromLTWH(0, y0, w, h - y0)));
  }

  void land(double day) {
    final col = Color.lerp(const Color(0xFF2A3B22), const Color(0xFF6B8F4E), day)!;
    final path = Path()..moveTo(0, h * .8)..quadraticBezierTo(w * .4, h * .76, w * .62, h * .8)..lineTo(w * .62, h)..lineTo(0, h)..close();
    c.drawPath(path, fill(col));
  }

  /// The ark: a wooden hull with a cabin, planks and a door that opens.
  void ark(Offset o, double aw, double s, {double door = 1, double tilt = 0}) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(tilt);
    final ah = aw * .32;
    final hull = Path()..moveTo(-aw * .55, -ah * .2)..lineTo(aw * .55, -ah * .2)..quadraticBezierTo(aw * .5, ah * .8, aw * .3, ah * .8)
      ..lineTo(-aw * .3, ah * .8)..quadraticBezierTo(-aw * .5, ah * .8, -aw * .55, -ah * .2)..close();
    c.drawPath(hull, fill(const Color(0xFF8B5A2B)));
    for (var k = 1; k < 4; k++) {
      c.drawLine(Offset(-aw * .5, -ah * .2 + k * ah * .25), Offset(aw * .5, -ah * .2 + k * ah * .25), line(const Color(0xFF5E3B1A), 1.4));
    }
    final cabin = Rect.fromLTRB(-aw * .35, -ah * 1.05, aw * .35, -ah * .2);
    c.drawRect(cabin, fill(const Color(0xFFA9743F)));
    final roof = Path()..moveTo(-aw * .42, -ah * 1.05)..lineTo(0, -ah * 1.55)..lineTo(aw * .42, -ah * 1.05)..close();
    c.drawPath(roof, fill(const Color(0xFF6B4120)));
    for (var k = 0; k < 3; k++) {
      c.drawRect(Rect.fromCenter(center: Offset(aw * (.05 + k * .1), -ah * .72), width: aw * .05, height: ah * .18), fill(const Color(0xFFFFE6A6).withValues(alpha: .85)));
    }
    final dr = Rect.fromLTRB(-aw * .28, -ah * .95, -aw * .12, -ah * .2);
    c.drawRect(dr, fill(const Color(0xFF2A1708)));
    if (door < 1) c.drawRect(Rect.fromLTRB(dr.left, dr.top + dr.height * door, dr.right, dr.bottom), fill(const Color(0xFF7A4A22)));
    c.restore();
  }

  /// A grassy card for animals to stand on.
  void meadow(Rect r, double v) {
    if (v <= 0) return;
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(16));
    c.drawRRect(rr, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [const Color(0xFF9FD3F0).withValues(alpha: v), const Color(0xFF5FA86A).withValues(alpha: v)], stops: const [.25, .26]).createShader(r));
  }

  void ramp(Offset a, Offset b) => c.drawLine(a, b, line(const Color(0xFF7A4A22), 5));

  /// A small cartoon animal; kinds cycle: sheep, cow, goat, pig, lion.
  void animal(Offset o, double sz, int kind, double s, {bool walk = true, double alpha = 1}) {
    if (sz <= .5 || alpha <= 0) return;
    const bodies = [Color(0xFFF5F2EA), Color(0xFF9C6B3E), Color(0xFFD9C7A6), Color(0xFFF2A7B5), Color(0xFFE0A23B)];
    final col = bodies[kind % bodies.length].withValues(alpha: alpha);
    final dark = const Color(0xFF2B2B2B).withValues(alpha: alpha);
    final step = walk ? math.sin(s * 10 + kind) * sz * .15 : 0.0;
    final lp = line(dark, sz * .12);
    for (final x in [-.35, -.15, .2, .38]) {
      final sw = (x < 0 ? step : -step);
      c.drawLine(o + Offset(x * sz, 0), o + Offset(x * sz + sw, sz * .45), lp);
    }
    if (kind % bodies.length == 0) { // sheep: fluffy
      for (final q in [Offset(-.3, -.1), Offset(0, -.2), Offset(.3, -.1), Offset(-.15, .05), Offset(.15, .05)]) {
        c.drawCircle(o + q * sz, sz * .27, fill(col));
      }
    } else {
      c.drawOval(Rect.fromCenter(center: o, width: sz * 1.1, height: sz * .6), fill(col));
    }
    final head = o + Offset(sz * .6, -sz * .25);
    c.drawOval(Rect.fromCenter(center: head, width: sz * .38, height: sz * .32), fill(kind % bodies.length == 0 ? dark : col));
    c.drawCircle(head + Offset(sz * .06, -sz * .04), sz * .04, fill(kind % bodies.length == 0 ? Colors.white : dark));
    if (kind % bodies.length == 4) c.drawCircle(head, sz * .3, line(const Color(0xFFA0601E).withValues(alpha: alpha), sz * .12));
  }

  /// Animals walking up the ramp into the ark in groups of [group]; returns how many groups are in.
  int march(Offset from, Offset to, double u, double s, {required int group, required int groups, required Color tint}) {
    var inside = 0;
    final start = Offset(-w * .25, from.dy + h * .05);
    for (var g = 0; g < groups; g++) {
      final t0 = g / groups * .8 + .1, t1 = t0 + .8 / groups + .15;
      final v = ((u - t0) / (t1 - t0)).clamp(0.0, 1.0);
      if (v >= 1) { inside++; continue; }
      final path = v < .5 ? Offset.lerp(start, from, v * 2)! : Offset.lerp(from, to, (v - .5) * 2)!;
      final fade = v > .9 ? (1 - v) * 10 : 1.0;
      final kind = g;
      for (var k = 0; k < group; k++) {
        final row = group == 2 ? k : k % 4, col = group == 2 ? 0 : k ~/ 4;
        final o = path + Offset(-col * w * .11 - row * w * .02, -row * h * .034);
        animal(o, h * (group == 2 ? .07 : .055), kind, s, alpha: fade);
      }
      if (v > 0 && v < .9) {
        final hl = path + Offset(0, -h * .1);
        c.drawCircle(hl, h * .032, fill(tint.withValues(alpha: .9)));
        text('$group', hl, h * .04, const Color(0xFF14203A), bold: true);
      }
    }
    return inside;
  }

  /// Birds flying into the ark in a flock of [n].
  void birds(Offset from, Offset to, double v, double s, int n) {
    if (v <= 0 || v >= 1) return;
    final ctr = Offset.lerp(from, to, Curves.easeInOut.transform(v))! + Offset(0, -math.sin(v * math.pi) * h * .12);
    final bp = line(Colors.white, 2);
    for (var k = 0; k < n; k++) {
      final o = ctr + Offset((k - n / 2) * w * .03, (k % 3) * h * .02 - (k - n / 2).abs() * h * .01);
      final f = math.sin(s * 14 + k) * 4;
      c.drawLine(o, o + Offset(-6, -4 - f), bp);
      c.drawLine(o, o + Offset(6, -4 - f), bp);
    }
  }

  /// A verse reference tag like a little scroll.
  void refTag(Offset at, String ref, Color col, double v, {bool small = false}) {
    if (v <= 0) return;
    final tp = TextPainter(textDirection: TextDirection.ltr, text: TextSpan(text: '📖 $ref', style: TextStyle(fontSize: small ? 11 : 13, color: const Color(0xFF14203A), fontWeight: FontWeight.w800)))..layout();
    final r = Rect.fromLTWH(at.dx - (1 - v) * 30, at.dy, tp.width + 18, tp.height + 10);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), fill(col.withValues(alpha: .95 * v)));
    tp.paint(c, r.topLeft + const Offset(9, 5));
  }

  /// A big round count badge ("2" / "7") that bumps when a group goes in.
  void countBadge(Offset o, String n, Color col, double v, int bumps, {double r = .1}) {
    if (v <= 0) return;
    final rr = w * r * v * (1 + .08 * math.sin(clock * 5) * (bumps > 0 ? 1 : 0));
    c.drawCircle(o, rr * 1.5, Paint()..shader = RadialGradient(colors: [col.withValues(alpha: .5), col.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: o, radius: rr * 1.5)));
    c.drawCircle(o, rr, fill(col));
    c.drawCircle(o, rr, line(Colors.white.withValues(alpha: .8), 2));
    text(n, o, rr * 1.2, const Color(0xFF14203A), bold: true);
  }

  /// Two halves, gold and ruby: the two passages side by side.
  void split(Color a, Color b, double v) {
    c.drawRect(Offset.zero & size, fill(const Color(0xFF0B1020)));
    c.drawRect(Rect.fromLTWH(0, 0, w / 2, h), fill(a.withValues(alpha: .18 * v)));
    c.drawRect(Rect.fromLTWH(w / 2, 0, w / 2, h), fill(b.withValues(alpha: .18 * v)));
    stars(.5);
  }

  /// A lightning bolt between the two sides: both cannot be true.
  void bolt(Offset o, double len, double v, double s) {
    if (v <= 0) return;
    final pts = [Offset(.1, -.5), Offset(-.08, -.05), Offset(.06, -.02), Offset(-.1, .5)];
    final path = Path()..moveTo(o.dx + pts[0].dx * len, o.dy + pts[0].dy * len);
    for (final q in pts.skip(1)) { path.lineTo(o.dx + q.dx * len, o.dy + q.dy * len * v); }
    c.drawPath(path, line(const Color(0xFFFFE27A).withValues(alpha: .4), 12));
    c.drawPath(path, line(const Color(0xFFFFF6C8), 4));
  }

  /// A dashed seam down the middle: two stories stitched together.
  void stitch(Offset top, double len, double v) {
    if (v <= 0) return;
    final pp = line(Colors.white.withValues(alpha: .7), 2);
    for (var y = 0.0; y < len * v; y += 16) {
      c.drawLine(top + Offset(-6, y), top + Offset(6, y + 8), pp);
      c.drawLine(top + Offset(6, y), top + Offset(-6, y + 8), pp);
    }
  }

  void text(String s, Offset center, double size, Color col, {bool bold = false, bool shadow = false}) {
    final tp = TextPainter(textDirection: TextDirection.ltr, text: TextSpan(text: s, style: TextStyle(fontSize: size, color: col, height: 1,
        fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
        shadows: shadow ? [Shadow(color: Colors.black.withValues(alpha: .5), blurRadius: 12, offset: const Offset(0, 4))] : null)))..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }
}
