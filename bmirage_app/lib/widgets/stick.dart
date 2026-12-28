import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Stick-figure animations for the topic videos. Each question gets one small acted scene,
/// picked from its words (flood → boat on the waves, Eden → tree and serpent, kings → crown…)
/// or, failing that, from its kind (contradiction → two people arguing…). Drawn in code: no files.
const stickActions = ['argue', 'read', 'shrug', 'sky', 'scale', 'prophet', 'history', 'flood', 'war', 'count', 'cross', 'tree', 'family', 'walk', 'king'];

final _rules = <(String, RegExp)>[
  ('flood', RegExp(r'\b(flood|ark|noah|rain)')),
  ('cross', RegExp(r'(crucif|\bcross\b|tomb|resurrect|risen|\bgrave)')),
  ('tree', RegExp(r'\b(eden|garden|tree|serpent|snake|fruit|adam|eve)\b')),
  ('war', RegExp(r'\b(kill|killed|war|battle|slay|slew|army|armies|sword|massacre|smite|smote|fight|fought)')),
  ('king', RegExp(r'\b(king|kings|reign|reigned|throne|queen|solomon)\b')),
  ('family', RegExp(r'(genealog|\bbegat|lineage|ancestor|grandfather|father of|son of|\bwi(fe|ves)\b|\bwom[ae]n\b|marr|daughter|brother|sister|mother)')),
  ('count', RegExp(r'(how many|how old|\bnumber|\bcount|census|years old|\bage\b|\d{2,})')),
  ('walk', RegExp(r'\b(journey|wilderness|travel|exodus|road|march|desert)')),
  ('sky', RegExp(r'\b(sun|moon|stars?|light|sky|firmament|heavens?)\b')),
];

const _byKind = {'contradiction': 'argue', 'science': 'sky', 'absurdity': 'shrug', 'history': 'history', 'morality': 'scale', 'prophecy': 'prophet'};

/// The scene for one question (English text is always present in the data).
String stickAction(Map<String, dynamic> it) {
  final words = '${it['title_en'] ?? ''}'.toLowerCase();
  for (final r in _rules) { if (r.$2.hasMatch(words)) return r.$1; }
  return _byKind[it['k']] ?? 'read';
}

class StickArt extends CustomPainter {
  final String action; final double t, loop; final Color ink, accent, gold, ruby, blue, green;
  StickArt({required this.action, required this.t, required this.loop, required this.ink, required this.accent,
    required this.gold, required this.ruby, required this.blue, required this.green});

  late Canvas _c; late double _s; // figure height
  double get _ph => loop * 2 * math.pi;
  double _in(double a, double b) => Curves.easeOutCubic.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  Paint _ln(Color c, [double w = 3.2]) => Paint()..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = c;
  Paint _fill(Color c) => Paint()..color = c;

  Offset _dir(double a, double f) => Offset(math.sin(a) * f, math.cos(a)); // 0 = straight down; + = towards facing

  /// One stick figure standing on [foot]. Angles are from straight down, positive towards [f]acing (+1 right, -1 left).
  /// Returns the two hand positions (back, front).
  (Offset, Offset) _fig(Offset foot, {double f = 1, double scale = 1, double armB = .25, double elbB = 0, double armF = -.25, double elbF = 0,
      double legB = -.18, double kneeB = 0, double legF = .18, double kneeF = 0, double lean = 0, double nod = 0, Color? color, bool crown = false}) {
    final s = _s * scale; final p = _ln(color ?? ink, 3.2 * scale.clamp(.7, 1));
    final hip = foot + Offset(0, -s * .46);
    final neck = hip + Offset(math.sin(lean) * f * s * .33, -math.cos(lean) * s * .33);
    final head = neck + Offset(math.sin(lean + nod) * f * s * .13, -math.cos(lean + nod) * s * .13);
    Offset limb(Offset o, double a1, double a2, double l) {
      final m = o + _dir(a1, f) * l; final e = m + _dir(a1 + a2, f) * l;
      _c.drawPath(Path()..moveTo(o.dx, o.dy)..lineTo(m.dx, m.dy)..lineTo(e.dx, e.dy), p);
      return e;
    }
    limb(hip, legB, kneeB, s * .24); limb(hip, legF, kneeF, s * .24);
    _c.drawLine(hip, neck, p);
    final sh = neck + Offset(0, s * .04);
    final hb = limb(sh, armB, elbB, s * .17), hf = limb(sh, armF, elbF, s * .17);
    _c.drawCircle(head, s * .1, p);
    _c.drawCircle(head + Offset(f * s * .04, -s * .01), s * .014, _fill(color ?? ink)); // eye
    if (crown) {
      final top = head + Offset(0, -s * .1); final w = s * .1;
      _c.drawPath(Path()..moveTo(top.dx - w, top.dy)..lineTo(top.dx - w, top.dy - w * .9)..lineTo(top.dx - w / 2, top.dy - w * .4)..lineTo(top.dx, top.dy - w)
        ..lineTo(top.dx + w / 2, top.dy - w * .4)..lineTo(top.dx + w, top.dy - w * .9)..lineTo(top.dx + w, top.dy)..close(), _fill(gold));
    }
    return (hb, hf);
  }

  void _text(String s, Offset c, double size, Color col, {double alpha = 1}) {
    final tp = TextPainter(textDirection: TextDirection.ltr, text: TextSpan(text: s,
        style: TextStyle(fontSize: size, color: col.withValues(alpha: alpha.clamp(0, 1)), fontWeight: FontWeight.w900)))..layout();
    tp.paint(_c, c - Offset(tp.width / 2, tp.height / 2));
  }

  void _bubble(Offset tail, String s, Color col, double v) {
    if (v <= 0) return;
    final c = tail + Offset(0, -_s * .2);
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: _s * .34 * v, height: _s * .24 * v), Radius.circular(_s * .08));
    _c.drawRRect(r, _fill(col.withValues(alpha: .16 * v)));
    _c.drawRRect(r, _ln(col.withValues(alpha: v), 2));
    _c.drawLine(Offset(c.dx, r.bottom), tail, _ln(col.withValues(alpha: v), 2));
    _text(s, c, _s * .16 * v, col);
  }

  void _ground(Size size, double y) => _c.drawLine(Offset(size.width * .06, y), Offset(size.width * .94, y), _ln(ink.withValues(alpha: .25), 2));

  @override
  void paint(Canvas canvas, Size size) {
    _c = canvas; _s = size.height * .64;
    final w = size.width, y = size.height - 6, cx = w / 2;
    final sw = math.sin(_ph), sw2 = math.sin(_ph * 2);
    final appear = _in(0, .25);
    canvas.saveLayer(Offset.zero & size, Paint()..color = Colors.white.withValues(alpha: appear));
    switch (action) {
      case 'argue':
        _ground(size, y);
        final aTalks = sw > 0;
        final (_, a) = _fig(Offset(cx - _s * .55, y), f: 1, armF: aTalks ? 2.2 + .3 * sw2 : .4, elbF: aTalks ? -.4 : .2, lean: aTalks ? .08 : 0);
        final (_, b) = _fig(Offset(cx + _s * .55, y), f: -1, armF: !aTalks ? 2.2 - .3 * sw2 : .4, elbF: !aTalks ? -.4 : .2, lean: !aTalks ? .08 : 0);
        _bubble(a + Offset(-_s * .05, -_s * .12), '!', gold, aTalks ? _in(.2, .4) : .35);
        _bubble(b + Offset(_s * .05, -_s * .12), '!', ruby, !aTalks ? _in(.2, .4) : .35);
      case 'read':
        _ground(size, y);
        final (h1, h2) = _fig(Offset(cx - _s * .35, y), armB: 1.25, elbB: .7, armF: 1.1, elbF: .9, nod: .25 + .12 * sw);
        final sc = Rect.fromPoints(h1 + Offset(-2, -_s * .1), h2 + Offset(_s * .08, _s * .04));
        _c.drawRect(sc, _fill(gold.withValues(alpha: .25))); _c.drawRect(sc, _ln(gold, 2));
        _text('?', Offset(cx + _s * .45, y - _s * .6 - 6 * sw), _s * .42 * _in(.4, .7), accent);
      case 'shrug':
        _ground(size, y);
        final b = 4 * sw2.abs();
        // both arms out and up: draw as two half-figures facing away from each other
        _fig(Offset(cx, y - b * .2), f: 1, armB: -1.2, elbB: -1.3, armF: 1.2, elbF: 1.3, nod: .1 * sw);
        for (var k = 0; k < 3; k++) {
          final p = (loop + k / 3) % 1;
          _text('?', Offset(cx + (k - 1) * _s * .35, y - _s * (.7 + .5 * p)), _s * .2, accent, alpha: (1 - p) * _in(.2, .5));
        }
      case 'sky':
        _ground(size, y);
        final sun = Offset(w * .74, y - _s * (.35 + .55 * _in(.1, .6)));
        for (var k = 0; k < 10; k++) {
          final a = k * math.pi / 5 + loop * math.pi;
          _c.drawLine(sun + Offset(math.cos(a), math.sin(a)) * _s * .17, sun + Offset(math.cos(a), math.sin(a)) * _s * .25, _ln(gold, 2.5));
        }
        _c.drawCircle(sun, _s * .13, _fill(gold));
        for (var k = 0; k < 5; k++) {
          _c.drawCircle(Offset(w * (.15 + k * .12), size.height * (.12 + (k % 2) * .1)), 2 + 1.5 * math.sin(_ph + k).abs(), _fill(ink.withValues(alpha: .6)));
        }
        final (_, hand) = _fig(Offset(w * .3, y), armF: 2.55, armB: .3, nod: -.35);
        _bubble(hand + Offset(-_s * .25, -_s * .02), '?', accent, _in(.5, .7));
      case 'scale':
        _ground(size, y);
        final (h1, h2) = _fig(Offset(cx, y), armB: -2.9, elbB: .2, armF: 2.9, elbF: -.2);
        final tilt = .3 * sw * _in(.2, .5);
        final mid = Offset((h1.dx + h2.dx) / 2, math.min(h1.dy, h2.dy) - 4);
        final arm = Offset(math.cos(tilt), math.sin(tilt)) * _s * .55;
        _c.drawLine(mid - arm, mid + arm, _ln(accent, 3.5));
        for (final (e, col) in [(mid - arm, gold), (mid + arm, ruby)]) {
          _c.drawLine(e, e + Offset(0, _s * .2), _ln(col.withValues(alpha: .7), 1.5));
          _c.drawArc(Rect.fromCenter(center: e + Offset(0, _s * .22), width: _s * .26, height: _s * .12), 0, math.pi, true, _fill(col.withValues(alpha: .8)));
        }
      case 'prophet':
        _ground(size, y);
        final (staffHand, point) = _fig(Offset(w * .28, y), armB: .5, elbB: -.5, armF: 1.9 + .15 * sw, lean: .05);
        _c.drawLine(staffHand + Offset(0, -_s * .25), Offset(staffHand.dx, y), _ln(gold, 3));
        _bubble(point + Offset(_s * .2, -_s * .15), '…', gold, _in(.15, .35));
        final xv = _in(.5, .65);
        if (xv > 0) {
          final c = point + Offset(_s * .2, -_s * .35); final r = _s * .16 * xv;
          _c.drawLine(c + Offset(-r, -r), c + Offset(r, r), _ln(ruby, 5)); _c.drawLine(c + Offset(r, -r), c + Offset(-r, r), _ln(ruby, 5));
        }
        _fig(Offset(w * .76, y), f: -1, armB: 1.3, elbB: 1.6, armF: 1.3, elbF: 1.6, nod: .18 * sw2, legF: .18 + .15 * sw2.abs());
      case 'history':
        _ground(size, y);
        final off = (loop * _s * .6) % (_s * .6);
        for (var x = w * .06 - off; x < w * .94; x += _s * .6) {
          if (x > w * .06) _c.drawLine(Offset(x, y + 3), Offset(x + _s * .25, y + 3), _ln(ink.withValues(alpha: .35), 2));
        }
        // a broken column
        final col = Rect.fromLTWH(w * .72, y - _s * .55, _s * .16, _s * .55);
        _c.drawPath(Path()..moveTo(col.left, col.bottom)..lineTo(col.left, col.top + 6)..lineTo(col.center.dx, col.top)..lineTo(col.right, col.top + 12)..lineTo(col.right, col.bottom)..close(), _ln(accent, 2.5));
        _walker(Offset(w * .34, y), sw);
      case 'flood':
        final bob = 5 * sw;
        final boat = Offset(cx, y - _s * .22 + bob);
        _c.drawPath(Path()..moveTo(boat.dx - _s * .5, boat.dy)..lineTo(boat.dx + _s * .5, boat.dy)..lineTo(boat.dx + _s * .36, boat.dy + _s * .2)..lineTo(boat.dx - _s * .36, boat.dy + _s * .2)..close(), _fill(gold.withValues(alpha: .85)));
        _fig(boat, scale: .8, armF: 2.6 + .4 * sw2, armB: .3);
        for (var k = 0; k < 2; k++) {
          final path = Path(); final wy = y - _s * .02 + k * 6;
          for (var x = 0.0; x <= w; x += 6) {
            final yy = wy + 5 * math.sin(x / 22 + _ph * (k == 0 ? 1 : -1));
            x == 0 ? path.moveTo(x, yy) : path.lineTo(x, yy);
          }
          _c.drawPath(path, _ln(blue.withValues(alpha: k == 0 ? 1 : .5), 3));
        }
        for (var k = 0; k < 6; k++) {
          final p = (loop * 2 + k / 6) % 1;
          _c.drawLine(Offset(w * (.1 + k * .16), size.height * p * .7), Offset(w * (.1 + k * .16) - 3, size.height * p * .7 + 9), _ln(blue.withValues(alpha: .6), 1.5));
        }
      case 'war':
        _ground(size, y);
        final hit = math.max(0.0, sw);
        final (_, a) = _fig(Offset(cx - _s * .42, y), armF: 1.4 + 1.0 * (1 - hit), elbF: -.2, lean: .1 * hit, legF: .4);
        final (_, b) = _fig(Offset(cx + _s * .42, y), f: -1, armF: 1.4 + 1.0 * (1 - hit), elbF: -.2, lean: .1 * hit, legF: .4);
        final sa = a + Offset(math.cos(-.9 + .9 * hit), math.sin(-.9 + .9 * hit)) * _s * .32;
        final sb = b + Offset(-math.cos(-.9 + .9 * hit), math.sin(-.9 + .9 * hit)) * _s * .32;
        _c.drawLine(a, sa, _ln(gold, 3)); _c.drawLine(b, sb, _ln(ruby, 3));
        if (hit > .85) {
          final m = Offset((sa.dx + sb.dx) / 2, (sa.dy + sb.dy) / 2);
          for (var k = 0; k < 6; k++) {
            final an = k * math.pi / 3;
            _c.drawLine(m, m + Offset(math.cos(an), math.sin(an)) * 10, _ln(accent, 2));
          }
        }
      case 'count':
        _ground(size, y);
        final (_, hand) = _fig(Offset(w * .26, y), armF: 2.3 + .2 * sw, nod: -.2);
        const nums = ['7', '40', '120', '969', '?'];
        for (var k = 0; k < 3; k++) {
          final p = (loop + k / 3) % 1;
          final n = nums[((loop * 3).floor() + k) % nums.length];
          _text(n, hand + Offset(_s * (.3 + .9 * p), -_s * (.1 + .5 * p)), _s * .2, n == '?' ? ruby : accent, alpha: math.sin(p * math.pi) * _in(.2, .4));
        }
      case 'cross':
        final hill = Path()..moveTo(w * .15, y)..quadraticBezierTo(cx, y - _s * .35, w * .85, y)..close();
        _c.drawPath(hill, _fill(ink.withValues(alpha: .12)));
        final top = Offset(cx - _s * .25, y - _s * 1.0);
        _c.drawLine(top, Offset(top.dx, y - _s * .25), _ln(gold, 5));
        _c.drawLine(top + Offset(-_s * .2, _s * .2), top + Offset(_s * .2, _s * .2), _ln(gold, 5));
        // tomb with its stone rolling away
        final tomb = Offset(w * .7, y - _s * .02);
        _c.drawArc(Rect.fromCenter(center: tomb, width: _s * .5, height: _s * .55), math.pi, math.pi, true, _fill(ink.withValues(alpha: .55)));
        final roll = _in(.3, .7);
        _c.drawCircle(tomb + Offset(_s * .38 * roll, -_s * .13), _s * .14, _fill(accent));
        _text('?', tomb + Offset(0, -_s * .5), _s * .22 * _in(.6, .8), ruby);
      case 'tree':
        _ground(size, y);
        final tr = Offset(w * .7, y);
        _c.drawLine(tr, tr + Offset(0, -_s * .55), _ln(gold, 6));
        _c.drawCircle(tr + Offset(0, -_s * .75), _s * .3, _fill(green.withValues(alpha: .8)));
        for (var k = 0; k < 4; k++) { _c.drawCircle(tr + Offset(math.cos(k * 1.6) * _s * .17, -_s * .75 + math.sin(k * 1.6) * _s * .14), 5, _fill(ruby)); }
        final snake = Path();
        for (var k = 0; k <= 20; k++) {
          final yy = -_s * .05 - k / 20 * _s * .5;
          final pt = tr + Offset(7 * math.sin(k * .9 + _ph * 2), yy);
          k == 0 ? snake.moveTo(pt.dx, pt.dy) : snake.lineTo(pt.dx, pt.dy);
        }
        _c.drawPath(snake, _ln(accent, 3));
        _fig(Offset(w * .32, y), armF: 1.9 + .25 * sw * _in(.3, .5), lean: .06);
      case 'family':
        _ground(size, y);
        final xs = [w * .26, w * .5, w * .72]; final sc = [1.0, .82, .6];
        final heads = <Offset>[];
        for (var k = 0; k < 3; k++) {
          final v = _in(.08 + k * .12, .3 + k * .12);
          if (v <= 0) continue;
          _fig(Offset(xs[k], y), scale: sc[k] * (.6 + .4 * v), armF: .35 + .1 * math.sin(_ph + k), armB: -.35);
          heads.add(Offset(xs[k], y - _s * sc[k] * .98));
        }
        for (var k = 1; k < heads.length; k++) { _c.drawLine(heads[k - 1] + Offset(10, 0), heads[k] - Offset(10, 0), _ln(accent.withValues(alpha: .6), 2)); }
        _text('?', Offset(w * .86, y - _s * .55 + 4 * sw), _s * .3 * _in(.5, .7), ruby);
      case 'walk':
        final dune = Path()..moveTo(0, y)..quadraticBezierTo(w * .3, y - _s * .18, w * .55, y)..quadraticBezierTo(w * .8, y - _s * .25, w, y)..close();
        _c.drawPath(dune, _fill(gold.withValues(alpha: .25)));
        _c.drawCircle(Offset(w * .85, size.height * .2), _s * .1, _fill(gold));
        _walker(Offset(w * (.15 + .6 * loop), y - 2), sw);
      case 'king':
      default:
        _ground(size, y);
        _c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - _s * .32, y - _s * .75, _s * .64, _s * .75), const Radius.circular(8)), _fill(accent.withValues(alpha: .18)));
        final (_, hand) = _fig(Offset(cx, y), crown: true, armF: 2.7 + .15 * sw, armB: .4);
        _c.drawLine(hand, hand + Offset(0, -_s * .25), _ln(gold, 3));
        _c.drawCircle(hand + Offset(0, -_s * .28), 5, _fill(gold));
        for (final dx in [-1.0, 1.0]) { _fig(Offset(cx + dx * _s * .7, y), f: -dx, scale: .62, lean: .5 + .15 * sw.abs(), armF: .9, armB: .8); }
    }
    canvas.restore();
  }

  void _walker(Offset foot, double sw) {
    _fig(foot + Offset(0, -2 * sw.abs()), legB: -.45 * sw, legF: .45 * sw, kneeB: .2, kneeF: .2, armB: .45 * sw, armF: -.45 * sw, elbB: -.3, elbF: -.3, lean: .06);
  }

  @override
  bool shouldRepaint(StickArt o) => o.t != t || o.loop != loop || o.action != action;
}
