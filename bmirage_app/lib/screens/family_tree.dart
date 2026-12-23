import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/kinship.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';
import 'families.dart';

// ═════════════════════════════ layout ═════════════════════════════

/// Places every person of a chapter: generations as rows, each person's children centred under
/// them, people who married in standing beside their partner. Pure geometry, no widgets.
class TreeLayout {
  static const nodeW = 108.0, gapX = 20.0, rowH = 178.0, pad = 80.0, avatarR = 28.0;
  final Map<String, Offset> pos; // centre of each avatar
  final Size size;
  final Map<String, int> gen;
  const TreeLayout(this.pos, this.size, this.gen);

  static String? lp(Map<String, Map<String, dynamic>> pp, String id) {
    final p = pp[id]!;
    if (pp.containsKey(p['father'])) return p['father'] as String;
    if (pp.containsKey(p['mother'])) return p['mother'] as String;
    return null;
  }

  /// Row of each person: one below their deepest parent. People with no parents listed stand on
  /// their partner's row (they married in), or one row above their eldest child, else at the top.
  static Map<String, int> generations(Map<String, Map<String, dynamic>> pp, List<Map<String, dynamic>> rels) {
    List<String> parents(String id) => [pp[id]!['father'], pp[id]!['mother']].whereType<String>().where(pp.containsKey).toList();
    final orphan = {for (final id in pp.keys) if (parents(id).isEmpty) id};
    const mar = {'wife', 'levirate', 'betrothed', 'concubine'};
    final partner = <String, String>{};
    for (final id in orphan) { // a spouse first (as the layout stands them together), else any partner with parents
      for (final r in [...rels.where((r) => mar.contains(r['t'])), ...rels.where((r) => !mar.contains(r['t']))]) {
        final o = r['a'] == id ? r['b'] : r['b'] == id ? r['a'] : null;
        if (o is String && pp.containsKey(o) && o != id && (mar.contains(r['t']) || !orphan.contains(o))) { partner[id] = o; break; }
      }
    }
    final g = {for (final id in pp.keys) id: 0};
    for (var pass = 0; pass < 12; pass++) {
      var changed = false;
      for (final id in pp.keys) {
        int v;
        if (!orphan.contains(id)) {
          v = parents(id).map((p) => g[p]! + 1).reduce(math.max);
        } else if (partner[id] != null) {
          v = g[partner[id]]!;
        } else {
          final kids = pp.values.where((p) => p['father'] == id || p['mother'] == id).map((p) => g[p['id']]!);
          v = kids.isEmpty ? 0 : math.max(0, kids.reduce(math.min) - 1);
        }
        if (v != g[id]) { g[id] = v; changed = true; }
      }
      if (!changed) break;
    }
    final top = g.values.fold(1 << 30, math.min);
    return g.map((k, v) => MapEntry(k, v - top));
  }

  /// [rows] lets a part of the family keep the rows worked out for the whole family.
  factory TreeLayout.of(Map<String, Map<String, dynamic>> pp, List<Map<String, dynamic>> rels, {Map<String, int>? rows}) {
    final Map<String, int> gen;
    if (rows == null) { gen = generations(pp, rels); } else { // mutable: married-in people move to their partner's row below
      final top = pp.keys.map((i) => rows[i] ?? 0).fold(1 << 30, math.min);
      gen = {for (final i in pp.keys) i: (rows[i] ?? 0) - top};
    }
    final ids = pp.keys.toList();
    final parent = {for (final id in ids) id: lp(pp, id)};
    final kids = <String, List<String>>{};
    for (final id in ids) {
      final p = parent[id];
      if (p != null) (kids[p] ??= []).add(id);
    }
    // married-in partners stand beside the one with parents in this tree
    const marFirst = ['wife', 'levirate', 'betrothed', 'concubine'];
    final sortedRels = [...rels]..sort((a, b) => (marFirst.contains(a['t']) ? 0 : 1) - (marFirst.contains(b['t']) ? 0 : 1));
    final attachedTo = <String, String>{};
    final unit = {for (final id in ids) id: <String>[id]};
    for (final id in ids.where((i) => parent[i] == null)) {
      for (final r in sortedRels) {
        if (r['a'] != id && r['b'] != id) continue;
        final o = (r['a'] == id ? r['b'] : r['a']) as String;
        if (!pp.containsKey(o) || o == id || attachedTo.containsKey(o)) continue;
        if (parent[o] != null || ids.indexOf(o) < ids.indexOf(id)) {
          var anchor = o;
          while (attachedTo.containsKey(anchor)) { anchor = attachedTo[anchor]!; }
          attachedTo[id] = anchor;
          unit[anchor]!.add(id);
          if (rows != null) { // a part of the family: whoever married in stands beside their partner, if still above their own children
            final to = gen[anchor] ?? 0;
            final kidRows = kidsOf(pp, id).map((k) => gen[k] ?? 0);
            if (kidRows.every((r) => r > to)) gen[id] = to;
          }
          break;
        }
      }
    }
    List<String> unitKids(String a) => [for (final m in unit[a]!) ...?kids[m]];
    final width = <String, double>{};
    double w(String id, [int depth = 0]) {
      if (width[id] != null) return width[id]!;
      final n = unit[id]!.length;
      final uw = n * nodeW + (n - 1) * gapX;
      final ks = depth > 40 ? const <String>[] : unitKids(id);
      final kw = ks.isEmpty ? 0.0 : ks.map((k) => w(k, depth + 1)).reduce((a, b) => a + b) + gapX * (ks.length - 1);
      return width[id] = math.max(uw, kw);
    }
    final pos = <String, Offset>{};
    void place(String id, double left, [int depth = 0]) {
      final ww = w(id);
      final ks = depth > 40 ? const <String>[] : unitKids(id);
      if (ks.isNotEmpty) {
        final kw = ks.map((k) => w(k)).reduce((a, b) => a + b) + gapX * (ks.length - 1);
        var x = left + (ww - kw) / 2;
        for (final k in ks) {
          if (!pos.containsKey(k)) place(k, x, depth + 1);
          x += w(k) + gapX;
        }
      }
      final members = unit[id]!;
      final uw = members.length * nodeW + (members.length - 1) * gapX;
      var x = left + (ww - uw) / 2 + nodeW / 2;
      for (final m in members) {
        pos[m] = Offset(x, pad + 30 + (gen[m] ?? 0) * rowH);
        x += nodeW + gapX;
      }
    }
    var left = pad;
    for (final id in ids.where((i) => parent[i] == null && !attachedTo.containsKey(i))) {
      place(id, left);
      left += w(id) + gapX * 3;
    }
    for (final id in ids.where((i) => !pos.containsKey(i))) { // safety: anything unplaced goes on the right
      pos[id] = Offset(left + nodeW / 2, pad + 30 + (gen[id] ?? 0) * rowH);
      left += nodeW + gapX;
    }
    final maxX = pos.values.map((o) => o.dx).fold(0.0, math.max) + nodeW / 2 + pad;
    final maxY = pos.values.map((o) => o.dy).fold(0.0, math.max) + 110 + pad;
    return TreeLayout(pos, Size(math.max(maxX, 360), maxY), gen);
  }

  static List<String> kidsOf(Map<String, Map<String, dynamic>> pp, String id) =>
      [for (final p in pp.values) if (p['father'] == id || p['mother'] == id) p['id'] as String];

  static int _descCount(Map<String, Map<String, dynamic>> pp, String id, [int depth = 0]) =>
      depth > 30 ? 0 : kidsOf(pp, id).fold(0, (n, k) => n + 1 + _descCount(pp, k, depth + 1));

  /// Where a big family splits: the first person (from [under], or the eldest root with the most
  /// descendants) with two or more children who have children of their own. Those children head
  /// the branches. Empty when the family does not split usefully.
  static List<String> branchHeads(Map<String, Map<String, dynamic>> pp, [String? under]) {
    var h = under ?? (pp.keys.where((i) => lp(pp, i) == null).toList()..sort((a, b) => _descCount(pp, b) - _descCount(pp, a))).firstOrNull;
    if (h == null) return const [];
    for (var guard = 0; guard < 30; guard++) {
      final ks = kidsOf(pp, h!).where((k) => kidsOf(pp, k).isNotEmpty).toList();
      if (ks.length >= 2) return ks;
      if (ks.length == 1) { h = ks.first; } else { return const []; }
    }
    return const [];
  }

  /// One branch: its head, all their descendants, everyone they partnered with, and the head's
  /// ancestors so the reader sees where the branch hangs.
  static Set<String> branchOf(Map<String, Map<String, dynamic>> pp, List<Map<String, dynamic>> rels, String head) {
    final s = <String>{head};
    final todo = [head];
    while (todo.isNotEmpty) { for (final k in kidsOf(pp, todo.removeLast())) { if (s.add(k)) todo.add(k); } }
    for (final r in rels) {
      if (s.contains(r['a']) && pp.containsKey(r['b'])) s.add(r['b'] as String);
      if (s.contains(r['b']) && pp.containsKey(r['a'])) s.add(r['a'] as String);
    }
    final up = [head];
    while (up.isNotEmpty) {
      final p = pp[up.removeLast()];
      for (final k in ['father', 'mother']) { if (pp.containsKey(p?[k]) && s.add(p![k] as String)) up.add(p[k] as String); }
    }
    return s;
  }

  /// Between two layouts: people new in [b] grow out of where their parent stood in [a].
  static TreeLayout lerp(TreeLayout a, TreeLayout b, Map<String, Map<String, dynamic>> pp, double t) {
    Offset start(String id) {
      if (a.pos[id] case final Offset o) return o;
      for (final k in ['father', 'mother']) { if (a.pos[pp[id]?[k]] case final Offset o) return o; }
      return b.pos[id]!;
    }
    return TreeLayout({for (final e in b.pos.entries) e.key: Offset.lerp(start(e.key), e.value, t)!},
        Size(math.max(a.size.width, b.size.width), math.max(a.size.height, b.size.height)), b.gen);
  }

  Rect bounds(Iterable<String> ids) {
    final ps = ids.map((i) => pos[i]).whereType<Offset>().toList();
    if (ps.isEmpty) return Offset.zero & size;
    var r = Rect.fromCenter(center: ps.first, width: 1, height: 1);
    for (final p in ps) { r = r.expandToInclude(Rect.fromCenter(center: p, width: 1, height: 1)); }
    return Rect.fromLTRB(r.left - nodeW * .75, r.top - 70, r.right + nodeW * .75, r.bottom + 70);
  }
}

// ═════════════════════════════ links ═════════════════════════════

class _Link {
  final String key, a, b; final String kind; // 'kid' | rel type
  final String? a2; // a child's other parent, when standing beside the first
  const _Link(this.key, this.a, this.b, this.kind, [this.a2]);
}

/// Parent → child branches (from the couple when both parents stand together) and relation links.
List<_Link> _linksOf(Map<String, Map<String, dynamic>> pp, List<Map<String, dynamic>> rels) => [
      for (final c in pp.values)
        if (TreeLayout.lp(pp, c['id']) case final String p)
          _Link('$p>${c['id']}', p, c['id'] as String, 'kid', [c['father'], c['mother']].whereType<String>().where((x) => x != p && pp.containsKey(x)).firstOrNull),
      for (final r in rels)
        if (pp.containsKey(r['a']) && pp.containsKey(r['b'])) _Link('${r['a']}+${r['b']}', r['a'] as String, r['b'] as String, r['t'] as String),
    ];

class _TreePainter extends CustomPainter {
  final TreeLayout lay; final List<_Link> links; final Map<String, double> prog; final DC d;
  final Set<String> path; final double pulse; final Set<String> dim;
  final Map<String, Color> tint; final double flow;
  _TreePainter(this.lay, this.links, this.prog, this.d, this.path, this.pulse, this.dim, {this.tint = const {}, this.flow = 0});

  static const ill = {'incest', 'adultery', 'rape', 'attempt', 'prostitute'};
  static const tau = math.pi * 2;
  static const sap = Color(0xFFFFE7A3);

  Path _kidPath(_Link l) {
    final from = lay.pos[l.a]!, to = lay.pos[l.b]!;
    final other = l.a2 == null ? null : lay.pos[l.a2];
    final together = other != null && (other.dy - from.dy).abs() < 4 && (other.dx - from.dx).abs() < TreeLayout.nodeW + TreeLayout.gapX + 2;
    // from the middle of the couple's marriage line, or from under a single parent's name
    final start = together ? Offset((from.dx + other.dx) / 2, from.dy) : Offset(from.dx, from.dy + 66);
    final end = Offset(to.dx, to.dy - TreeLayout.avatarR - 6);
    final drop = together ? Offset(start.dx, from.dy + 74) : start;
    final midY = (drop.dy + end.dy) / 2;
    final p = Path()..moveTo(start.dx, start.dy);
    if (together) p.lineTo(drop.dx, drop.dy);
    return p..cubicTo(drop.dx, midY, end.dx, midY, end.dx, end.dy);
  }

  Path _relPath(_Link l) {
    final a = lay.pos[l.a]!, b = lay.pos[l.b]!;
    final left = a.dx <= b.dx ? a : b, right = a.dx <= b.dx ? b : a;
    if ((a.dy - b.dy).abs() < 4) {
      final sameUnit = (right.dx - left.dx) < TreeLayout.nodeW + TreeLayout.gapX + 2;
      final s = Offset(left.dx + TreeLayout.avatarR + 3, left.dy), e = Offset(right.dx - TreeLayout.avatarR - 3, right.dy);
      if (sameUnit) return Path()..moveTo(s.dx, s.dy)..lineTo(e.dx, e.dy);
      final lift = math.min(90.0, 22 + (e.dx - s.dx) * .12);
      return Path()..moveTo(left.dx, left.dy - TreeLayout.avatarR - 2)..quadraticBezierTo((left.dx + right.dx) / 2, left.dy - TreeLayout.avatarR - lift, right.dx, right.dy - TreeLayout.avatarR - 2);
    }
    final mid = Offset((a.dx + b.dx) / 2 + 40, (a.dy + b.dy) / 2);
    return Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);
  }

  Color _col(String kind) => kind == 'kid' ? d.gold : (kind == 'rape' || kind == 'attempt') ? d.ruby : ill.contains(kind) ? d.amber : kind == 'concubine' ? d.teal : d.ruby.withValues(alpha: .9);

  double _seed(String k) => (k.hashCode % 1000) / 1000;

  /// A living branch: thick gold bark at the parent tapering into the child's colour, a soft glow,
  /// leaves that sprout as it grows and sway, and drops of light flowing down to the child.
  void _branch(Canvas canvas, _Link l, ui.PathMetric m, double t, bool faded, bool onPath) {
    final len = m.length * t;
    if (len < 1) return;
    final to = tint[l.b] ?? d.gold, bark = d.gold;
    final seg = m.extractPath(0, len);
    if (!faded) {
      canvas.drawPath(seg, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = onPath ? 16 : 10
        ..color = (onPath ? DC.goldFill : to).withValues(alpha: onPath ? .30 + .18 * pulse : (d.dark ? .16 : .10))..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    }
    final n = math.max(4, (len / 7).ceil());
    Offset? prev;
    final stroke = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i <= n; i++) {
      final dist = len * i / n;
      final tan = m.getTangentForOffset(dist);
      if (tan == null) continue;
      final f = dist / m.length;
      if (prev != null) {
        stroke
          ..strokeWidth = (onPath ? 6.5 : 5.2) - 3.0 * f
          ..color = Color.lerp(onPath ? DC.goldFill : bark, to, Curves.easeIn.transform(f))!.withValues(alpha: faded ? .14 : .95);
        canvas.drawLine(prev, tan.position, stroke);
      }
      prev = tan.position;
    }
    if (faded) return;
    final sd = _seed(l.key);
    // leaves
    {
      const at = [.22, .42, .62, .8];
      for (var i = 0; i < at.length; i++) {
        final grow = ((t - at[i]) / .18).clamp(0.0, 1.0);
        if (grow <= 0) continue;
        final tan = m.getTangentForOffset(m.length * at[i]);
        if (tan == null) continue;
        final side = (i + (sd * 10).floor()).isEven ? 1.0 : -1.0;
        final sway = .28 * math.sin(flow * tau * 2 + sd * 9 + i * 1.7);
        final ang = -tan.angle + side * (math.pi / 2 - .7) + sway;
        final col = i == 3 && sd > .55 ? d.amber : (i.isEven ? d.emerald : Color.lerp(d.emerald, d.teal, .45)!);
        _leaf(canvas, tan.position, ang, Curves.elasticOut.transform(grow) * (.85 + .3 * ((sd * (i + 3)) % 1)), col);
      }
    }
    // a spark leads the growing tip; once grown, drops of light flow down
    if (t < 1) {
      final tan = m.getTangentForOffset(len);
      if (tan != null) _spark(canvas, tan.position, 1);
    } else {
      for (var j = 0; j < 2; j++) {
        final u = (flow * 2 + sd + j * .5) % 1.0;
        final tan = m.getTangentForOffset(m.length * u);
        if (tan == null) continue;
        _spark(canvas, tan.position, math.sin(u * math.pi) * .8);
      }
    }
  }

  void _spark(Canvas canvas, Offset c, double a) {
    if (a <= 0) return;
    canvas.drawCircle(c, 9, Paint()..shader = ui.Gradient.radial(c, 9, [sap.withValues(alpha: .7 * a), DC.goldFill.withValues(alpha: .25 * a), DC.goldFill.withValues(alpha: 0)], [0, .4, 1]));
    canvas.drawCircle(c, 2.4, Paint()..color = Colors.white.withValues(alpha: .95 * a));
  }

  void _leaf(Canvas canvas, Offset at, double angle, double s, Color col) {
    canvas.save();
    canvas.translate(at.dx, at.dy); canvas.rotate(angle); canvas.scale(s);
    final leaf = Path()..moveTo(1, 0)..quadraticBezierTo(7, -7.5, 17, 0)..quadraticBezierTo(7, 7.5, 1, 0)..close();
    canvas.drawPath(leaf, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(17, 0), [Color.lerp(col, Colors.white, d.dark ? .35 : .15)!, col, Color.lerp(col, Colors.black, .2)!], [0, .5, 1]));
    canvas.drawLine(const Offset(2, 0), const Offset(14, 0), Paint()..strokeWidth = .7..color = Colors.white.withValues(alpha: .45));
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // relation threads first, branches on top
    for (final kidPass in [false, true]) {
      for (final l in links) {
        if ((l.kind == 'kid') != kidPass) continue;
        final t = prog[l.key] ?? 0;
        if (t <= 0 || !lay.pos.containsKey(l.a) || !lay.pos.containsKey(l.b)) continue;
        final faded = dim.contains(l.a) || dim.contains(l.b);
        final onPath = path.contains(l.a) && path.contains(l.b);
        final full = l.kind == 'kid' ? _kidPath(l) : _relPath(l);
        for (final m in full.computeMetrics()) {
          if (l.kind == 'kid') { _branch(canvas, l, m, t, faded, onPath); } else { _relation(canvas, l, m, t, faded, onPath); }
        }
      }
    }
  }

  void _relation(Canvas canvas, _Link l, ui.PathMetric m, double t, bool faded, bool onPath) {
    final col = _col(l.kind);
    final len = m.length * t;
    final seg = m.extractPath(0, len);
    final paint = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = onPath ? 4.2 : 2.6
      ..color = col.withValues(alpha: faded ? .14 : .92);
    if (!faded) {
      canvas.drawPath(seg, Paint()..style = PaintingStyle.stroke..strokeWidth = onPath ? 14 : 8
        ..color = (onPath ? DC.goldFill : col).withValues(alpha: onPath ? .26 + .16 * pulse : .10 + .10 * pulse)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    }
    if (ill.contains(l.kind) && !faded) {
      final dash = Path();
      for (var x = 0.0; x < len; x += 12) { dash.addPath(m.extractPath(x, math.min(x + 7, len)), Offset.zero); }
      canvas.drawPath(dash, paint);
      if (l.kind == 'rape' || l.kind == 'attempt') {
        canvas.drawPath(seg, Paint()..style = PaintingStyle.stroke..strokeWidth = 10..color = d.ruby.withValues(alpha: .12 + .2 * pulse)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      }
    } else {
      canvas.drawPath(seg, paint);
    }
    if (t < 1 && !faded) {
      final tan = m.getTangentForOffset(len);
      if (tan != null) _spark(canvas, tan.position, 1);
    }
    if (t >= 1) {
      final tan = m.getTangentForOffset(m.length / 2);
      if (tan == null) return;
      _badge(canvas, tan.position, l.kind, faded);
    }
  }

  void _badge(Canvas canvas, Offset c, String kind, bool faded) {
    final col = _col(kind);
    final r = 10.5 + (faded ? 0 : 1.5 * pulse);
    if (!faded) canvas.drawCircle(c, r + 6, Paint()..shader = ui.Gradient.radial(c, r + 6, [col.withValues(alpha: .35), col.withValues(alpha: 0)]));
    canvas.drawCircle(c, r, Paint()..color = Color.alphaBlend(col.withValues(alpha: faded ? .08 : .22), d.surface));
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = col.withValues(alpha: faded ? .2 : .95));
    if (!ill.contains(kind) && kind != 'concubine') { TentIcon.draw(canvas, c, 12.5, col.withValues(alpha: faded ? .3 : 1)); return; }
    final icon = kind == 'rape' ? Icons.report_rounded : kind == 'attempt' ? Icons.block_rounded : ill.contains(kind) ? Icons.warning_amber_rounded
        : kind == 'concubine' ? Icons.link_rounded : Icons.favorite_rounded;
    final tp = TextPainter(textDirection: TextDirection.ltr, text: TextSpan(text: String.fromCharCode(icon.codePoint),
        style: TextStyle(fontFamily: icon.fontFamily, package: icon.fontPackage, fontSize: 13, color: col.withValues(alpha: faded ? .3 : 1))))..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_TreePainter o) => true;
}

// ═════════════════════════════ person node ═════════════════════════════

class _Node extends StatelessWidget {
  final Map<String, dynamic> p; final double appear; final String? kin; final Color? kinColor; final bool me, dimmed, hurt, onPath;
  final double pulse, flow; final VoidCallback onTap; final VoidCallback onLong;
  const _Node({required this.p, required this.appear, this.kin, this.kinColor, required this.me, required this.dimmed, required this.hurt,
      required this.onPath, required this.pulse, this.flow = 0, required this.onTap, required this.onLong});

  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    final f = p['sex'] == 'f';
    final base = f ? d.amethyst : d.sapphire;
    final name = nameOf(p);
    final unknown = name.trim().isEmpty;
    final initial = unknown ? '?' : name.characters.first;
    final icon = p['icon'] as String?;
    final s = Curves.elasticOut.transform(appear.clamp(0.0, 1.0));
    final ring = me ? d.goldStrong : hurt ? d.ruby : onPath ? d.gold : base.withValues(alpha: .85);
    return Opacity(
      opacity: (dimmed ? .32 : 1) * Curves.easeOut.transform(appear.clamp(0.0, 1.0)),
      child: Transform.scale(scale: .2 + .8 * s, alignment: const Alignment(0, -.1), child: GestureDetector(
        behavior: HitTestBehavior.opaque, onTap: onTap, onLongPress: onLong,
        child: SizedBox(width: TreeLayout.nodeW, child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: 22, child: kin == null ? null : Center(child: Container(
            constraints: const BoxConstraints(maxWidth: TreeLayout.nodeW + 10),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(color: (kinColor ?? d.gold).withValues(alpha: .92), borderRadius: BorderRadius.circular(99),
                boxShadow: [BoxShadow(color: (kinColor ?? d.gold).withValues(alpha: .35), blurRadius: 8)]),
            child: Text(kin!, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                style: T.label(context, lang: lang, size: 10.5, w: 700, color: d.dark ? d.bg : Colors.white)),
          ))),
          const SizedBox(height: 8),
          SizedBox(width: 60, height: 60, child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
            Positioned(left: -40, top: -40, right: -40, bottom: -40, child: IgnorePointer(child: CustomPaint(painter: _AuraPainter(
                base: base, ring: ring, flow: flow, pulse: pulse, appear: appear, me: me, strong: me || hurt || onPath, dimmed: dimmed,
                seed: ('${p['id']}'.hashCode % 1000) / 1000, dark: d.dark)))),
            Container(
              width: 56, height: 56, alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(center: const Alignment(-.35, -.45), radius: 1.0, colors: [
                  Color.lerp(base, Colors.white, .3)!, Color.lerp(base, Colors.black, d.dark ? .25 : .05)!, Color.lerp(base, Colors.black, d.dark ? .62 : .5)!], stops: const [0, .5, 1]),
                border: Border.all(color: ring, width: me ? 3 : 2),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: d.dark ? .45 : .18), blurRadius: 10, offset: const Offset(0, 4))]),
              child: Stack(alignment: Alignment.center, children: [
                Positioned(top: 4, left: 10, right: 10, height: 20, child: DecoratedBox(decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.elliptical(30, 14)),
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.white.withValues(alpha: .55), Colors.white.withValues(alpha: 0)])))),
                icon != null
                  ? Text(icon, style: const TextStyle(fontSize: 24, fontFamilyFallback: Fonts.emoji))
                  : Text(initial, style: T.title(context, regional: hasIndic(initial), lang: lang, size: 23, color: Colors.white).copyWith(
                      height: 1.1, shadows: const [Shadow(color: Color(0x66000000), blurRadius: 4)])),
              ]),
            ),
            if (me) Positioned(right: -4, top: -4, child: Container(width: 22, height: 22, alignment: Alignment.center,
                decoration: BoxDecoration(color: d.goldStrong, shape: BoxShape.circle, border: Border.all(color: d.bg, width: 2)),
                child: Icon(Icons.star_rounded, size: 14, color: d.onGold))),
            if (hurt && !me) Positioned(right: -3, top: -3, child: Icon(Icons.report_rounded, size: 18, color: d.ruby)),
          ])),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: d.surface.withValues(alpha: .86), borderRadius: BorderRadius.circular(9),
                border: Border.all(color: (me ? d.goldStrong : base).withValues(alpha: .45)),
                boxShadow: [BoxShadow(color: base.withValues(alpha: d.dark ? .25 : .12), blurRadius: 8)]),
            child: Text(unknown ? '—' : name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                style: T.label(context, lang: lang, size: 12.5, w: me ? 750 : 620).copyWith(height: 1.2)),
          ),
        ])),
      )),
    );
  }
}

/// The light around a person: a soft halo, a ring of light orbiting with a small moon, slow sun
/// rays for the chosen person, and a burst of sparkles when they first appear.
class _AuraPainter extends CustomPainter {
  final Color base, ring; final double flow, pulse, appear, seed; final bool me, strong, dimmed, dark;
  _AuraPainter({required this.base, required this.ring, required this.flow, required this.pulse, required this.appear, required this.me,
      required this.strong, required this.dimmed, required this.seed, required this.dark});
  static const tau = math.pi * 2;

  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    final glow = strong ? ring : base;
    c.drawCircle(o, 50, Paint()..shader = ui.Gradient.radial(o, 50, [glow.withValues(alpha: (strong ? .45 : .26) + .12 * pulse), glow.withValues(alpha: 0)], [.45, 1]));
    if (me) { // sun rays
      final rays = Paint()..strokeCap = StrokeCap.round..strokeWidth = 3;
      for (var i = 0; i < 14; i++) {
        final a = i / 14 * tau + flow * tau;
        final r1 = 36.0, r2 = 44.0 + 5 * math.sin(flow * tau * 3 + i);
        rays.color = DC.goldFill.withValues(alpha: .55);
        c.drawLine(o + Offset(math.cos(a), math.sin(a)) * r1, o + Offset(math.cos(a), math.sin(a)) * r2, rays);
      }
    }
    if (!dimmed) { // orbiting ring of light with a moon
      final r = 34.0;
      final rot = (flow * (strong ? 2 : 1) + seed) * tau;
      final rect = Rect.fromCircle(center: o, radius: r);
      final col = strong ? ring : Color.lerp(base, Colors.white, dark ? .3 : 0)!;
      c.save(); c.translate(o.dx, o.dy); c.rotate(rot); c.translate(-o.dx, -o.dy);
      c.drawArc(rect, 0, math.pi * 1.2, false, Paint()..style = PaintingStyle.stroke..strokeWidth = strong ? 2.6 : 1.8..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.sweep(o, [col.withValues(alpha: 0), col.withValues(alpha: strong ? 1 : .8)], [0, .6], TileMode.clamp, 0, math.pi * 1.2));
      final moon = o + Offset(math.cos(math.pi * 1.2), math.sin(math.pi * 1.2)) * r;
      c.drawCircle(moon, 6, Paint()..shader = ui.Gradient.radial(moon, 6, [Colors.white.withValues(alpha: .9), col.withValues(alpha: 0)]));
      c.drawCircle(moon, 2.2, Paint()..color = Colors.white);
      c.restore();
    }
    if (appear > 0 && appear < 1) { // birth burst
      final e = Curves.easeOutCubic.transform(appear);
      c.drawCircle(o, 28 + 34 * e, Paint()..style = PaintingStyle.stroke..strokeWidth = 3 * (1 - e)..color = DC.goldFill.withValues(alpha: 1 - e));
      for (var i = 0; i < 10; i++) {
        final a = i / 10 * tau + seed * tau;
        final p = o + Offset(math.cos(a), math.sin(a)) * (30 + 40 * e);
        c.drawCircle(p, 2.6 * (1 - e) + .5, Paint()..color = (i.isEven ? DC.goldFill : Color.lerp(base, Colors.white, .4)!).withValues(alpha: 1 - e));
      }
    }
  }
  @override
  bool shouldRepaint(_AuraPainter o) => true;
}

String nameOf(Map<String, dynamic>? p) => p == null ? '' : '${S.ui == 'en' ? (p['en'] ?? p['n'] ?? '') : (p['n'] ?? p['en'] ?? '')}';

// ═════════════════════════════ the tree view ═════════════════════════════

/// The family tree, full screen. Story mode replays the chapter step by step: people appear,
/// branches grow towards them and the camera follows. Explore mode shows the whole family; tap
/// anyone to see every other person's kinship word from their point of view, tap a second person
/// to light up how they are related.
class FamilyTreeScreen extends StatefulWidget {
  final Map<String, dynamic> ch, fam; final bool story;
  const FamilyTreeScreen({super.key, required this.ch, required this.fam, this.story = true});
  @override
  State<FamilyTreeScreen> createState() => _FamilyTreeScreenState();
}

class _FamilyTreeScreenState extends State<FamilyTreeScreen> with TickerProviderStateMixin {
  late final Map<String, Map<String, dynamic>> pp = {for (final p in List<Map<String, dynamic>>.from(widget.ch['people'])) p['id'] as String: p};
  late final List<Map<String, dynamic>> rels = List<Map<String, dynamic>>.from(widget.ch['rels'] ?? const []);
  late final List<Map<String, dynamic>> steps = List<Map<String, dynamic>>.from(widget.ch['steps'] ?? const []);
  late final TreeLayout full = TreeLayout.of(pp, rels);
  late TreeLayout _from = full, _to = full;
  TreeLayout get lay => _morph.isAnimating ? TreeLayout.lerp(_from, _to, pp, Curves.easeInOutCubic.transform(_morph.value)) : _to;
  late final Kinship kin = Kinship(pp, rels);
  late final List<_Link> links = _linksOf(pp, rels);
  late final Set<String> mentioned = {for (final s in steps) for (final k in List<String>.from(s['show'] ?? const [])) if (k.contains('+')) k};

  final _tc = TransformationController();
  late final AnimationController _grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  late final AnimationController _cam = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
  late final AnimationController _morph = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _flow = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  Animation<Matrix4>? _camAnim;
  KinWords? _words;
  String _noRel = '';

  late bool _story = widget.story && steps.isNotEmpty;
  int _step = 0; // story: steps shown 0.._step (steps.length = whole family)
  bool _playing = false;
  Set<String> _was = {}, _now = {}; // people visible before / after the current step
  Set<String> _wasR = {}, _nowR = {};
  String? _me, _other;
  final List<String> _branch = []; // branch heads chosen, outer to inner
  Size _view = Size.zero;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _tc.addListener(() {});
    _cam.addListener(() { if (_camAnim != null) _tc.value = _camAnim!.value; });
    _go(_story ? 0 : steps.length, animate: true, first: true);
    Repo.kinship(AppScope.read(context).lang!).then((k) {
      if (!mounted) return;
      final lang = AppScope.read(context).lang!;
      setState(() {
        _words = S.ui == 'en' ? KinWords(Map<String, dynamic>.from(k['en']), 'en') : KinWords(Map<String, dynamic>.from(k['w']), lang);
        _noRel = '${k['ui']?['noRel']?[S.ui == 'en' ? 'en' : 'r'] ?? ''}';
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_still) { _pulse.stop(); _flow.stop(); _grow.value = 1; } else if (!_pulse.isAnimating) { _pulse.repeat(reverse: true); _flow.repeat(); }
  }

  @override
  void dispose() { _flow.dispose(); _morph.dispose(); _grow.dispose(); _pulse.dispose(); _cam.dispose(); _tc.dispose(); super.dispose(); }

  (Set<String>, Set<String>) _visibleAt(int step) {
    if (step >= steps.length) return (pp.keys.toSet(), links.where((l) => l.kind != 'kid').map((l) => l.key).toSet());
    final n = <String>{}, r = <String>{};
    for (final s in steps.take(step + 1)) {
      for (final k in List<String>.from(s['show'] ?? const [])) {
        if (k.contains('+')) { r.add(k); } else if (pp.containsKey(k)) { n.add(k); }
      }
    }
    for (final l in links.where((l) => l.kind != 'kid')) { // relations no step mentions appear with their people
      final rev = '${l.b}+${l.a}';
      if (!mentioned.contains(l.key) && !mentioned.contains(rev) && n.contains(l.a) && n.contains(l.b)) r.add(l.key);
      if (r.contains(rev)) r.add(l.key);
    }
    return (n, r);
  }

  void _go(int step, {bool animate = true, bool first = false}) {
    _branch.clear();
    final (n, r) = _visibleAt(step.clamp(0, steps.length));
    _show(n, r, step: step, animate: animate, first: first);
  }

  late final List<String> _topHeads = TreeLayout.branchHeads(pp);
  bool get _showChips => !_story && pp.length > 14 && _topHeads.length >= 2;

  /// Explore one branch of a big family: [path] lists the chosen heads, outer to inner (empty = whole family).
  void _openPath(List<String> path) {
    setState(() { _branch..clear()..addAll(path); _me = null; _other = null; });
    final n = path.isEmpty ? pp.keys.toSet() : TreeLayout.branchOf(pp, rels, path.last);
    final r = {for (final l in links) if (l.kind != 'kid' && n.contains(l.a) && n.contains(l.b)) l.key};
    _show(n, r, step: steps.length);
  }

  void _show(Set<String> n, Set<String> r, {required int step, bool animate = true, bool first = false}) {
    // the tree only takes the room of the people shown so far, and reflows as the story grows
    final next = n.length == pp.length ? full : TreeLayout.of({for (final i in n) i: pp[i]!},
        [for (final r in rels) if (n.contains(r['a']) && n.contains(r['b'])) r], rows: full.gen);
    final now = lay;
    setState(() {
      _from = first ? next : now; _to = next;
      _was = first ? <String>{} : _now; _wasR = first ? <String>{} : _nowR;
      _now = n; _nowR = r; _step = step.clamp(0, steps.length);
    });
    _grow.forward(from: (animate && !_still) ? 0 : 1);
    _morph.forward(from: (animate && !_still && !first) ? 0 : 1);
    var fresh = n.difference(_was);
    if (fresh.isEmpty && step < steps.length) {
      final s = steps[_step];
      fresh = {for (final k in List<String>.from(s['show'] ?? const [])) ...k.split('+')}.where(pp.containsKey).toSet();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _view == Size.zero) return;
      if (step >= steps.length || !_story) { _fit(n, animate: !first); } else { _fit({...fresh, ..._focusContext(fresh)}, animate: !first); }
    });
  }

  /// Parents of the newly shown people, so the camera keeps where they come from in view.
  Set<String> _focusContext(Set<String> fresh) => {for (final id in fresh) if (TreeLayout.lp(pp, id) case final String p) if (_now.contains(p)) p};

  void _fit(Set<String> ids, {bool animate = true, double? minScale}) {
    final panel = (_story || _me != null) ? 250.0 : 150.0;
    final view = Size(_view.width, math.max(200, _view.height - panel));
    final pick = ids.isEmpty ? pp.keys.toSet() : ids;
    final r = _to.bounds(pick);
    // never smaller than readable: if they do not fit, centre on them and let the reader pan
    final minS = minScale ?? (_story ? .55 : .42);
    final s = math.min(math.min(view.width / r.width, view.height / r.height), 1.15).clamp(minS, 1.15);
    final fits = r.width * s <= view.width + 1;
    final pts = pick.map((i) => _to.pos[i]).whereType<Offset>().toList();
    final cx = fits || pts.isEmpty ? r.center.dx : pts.map((o) => o.dx).reduce((a, b) => a + b) / pts.length;
    final top = _showChips ? 118.0 : 70.0;
    final cy = r.height * s <= view.height - top ? r.center.dy : r.top + (view.height - top) / s / 2;
    final dx = view.width / 2 - cx * s, dy = top + (view.height - top) / 2 - cy * s;
    final target = Matrix4.identity()..translateByDouble(dx, dy, 0, 1)..scaleByDouble(s, s, 1, 1);
    if (!animate || _still) { _tc.value = target; return; }
    _camAnim = Matrix4Tween(begin: _tc.value, end: target).animate(CurvedAnimation(parent: _cam, curve: Curves.easeInOutCubic));
    _cam.forward(from: 0);
  }

  Future<void> _autoplay() async {
    setState(() => _playing = !_playing);
    while (_playing && mounted && _step < steps.length) {
      await Future.delayed(const Duration(milliseconds: 4200));
      if (!_playing || !mounted) break;
      _go(_step + 1);
    }
    if (mounted) setState(() => _playing = false);
  }

  void _tapPerson(String id) {
    setState(() {
      _playing = false;
      if (_me == null) {
        _me = id; _other = null;
        // zoom in on them and their closest family so the relation words can be read
        final near = {id, ...kin.par(id), ...kin.kids(id), ...kin.spouses(id).map((s) => s.id)}.where(_to.pos.containsKey).toSet();
        WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _fit(near, minScale: .8); });
      }
      else if (id == _me) { _other = null; personSheet(context, pp[id]!, pp, rels); }
      else if (id == _other) { personSheet(context, pp[id]!, pp, rels); }
      else { _other = id; }
    });
  }

  double _appear(String id) {
    if (!_now.contains(id)) return 0;
    if (_was.contains(id)) return 1;
    // newcomers: oldest generation first, a little stagger
    final g = full.gen[id] ?? 0, gens = (full.gen.values.fold(0, math.max) + 1).toDouble();
    final delay = (_was.isEmpty ? g / gens * .55 : 0.15);
    return ((_grow.value - delay) / .45).clamp(0.0, 1.0);
  }

  double _linkProg(_Link l) {
    final vis = l.kind == 'kid' ? (_now.contains(l.a) && _now.contains(l.b)) : _nowR.contains(l.key);
    if (!vis) return 0;
    final old = l.kind == 'kid' ? (_was.contains(l.a) && _was.contains(l.b)) : _wasR.contains(l.key);
    if (old) return 1;
    final g = (full.gen[l.b] ?? 0).toDouble(), gens = (full.gen.values.fold(0, math.max) + 1).toDouble();
    final delay = _was.isEmpty ? g / gens * .5 : 0.0;
    return Curves.easeInOutCubic.transform(((_grow.value - delay) / .5).clamp(0.0, 1.0));
  }

  Color _catColor(DC d, String c) => switch (c) { 'b' => d.gold, 's' => d.ruby, 'i' => d.teal, 'x' => d.amethyst, 'me' => d.goldStrong, _ => d.muted };

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final hurtIds = {for (final r in rels) if (r['t'] == 'rape' || r['t'] == 'attempt') ...[r['a'], r['b']]};
    final ks = <String, List<Map<String, dynamic>>>{if (_me != null) for (final id in pp.keys) id: kin.kin(_me!, id)};
    final pathIds = (_me != null && _other != null) ? kin.pathIds(_me!, _other!).toSet() : <String>{};
    final dim = _me == null ? <String>{} : {for (final e in ks.entries) if (Kinship.category(e.value) == 'n') e.key};
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarField(child: SizedBox.expand(child: LayoutBuilder(builder: (c, box) {
        final first = _view == Size.zero;
        _view = box.biggest;
        if (first) WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _fit(_story ? _visibleAt(_step).$1 : pp.keys.toSet(), animate: false); });
        return Stack(children: [
          Positioned.fill(child: InteractiveViewer(
            transformationController: _tc, constrained: false, minScale: .15, maxScale: 2.6,
            boundaryMargin: const EdgeInsets.all(600),
            onInteractionStart: (_) { if (_playing) setState(() => _playing = false); },
            child: AnimatedBuilder(animation: Listenable.merge([_grow, _pulse, _morph, _flow]), builder: (c, _) {
              final pulse = _still ? .5 : _pulse.value;
              final flow = _flow.value;
              final tint = {for (final id in pp.keys) id: pp[id]!['sex'] == 'f' ? d.amethyst : d.sapphire};
              final lay = this.lay;
              return SizedBox.fromSize(size: lay.size, child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: CustomPaint(painter: _TreePainter(lay, links, {for (final l in links) l.key: _linkProg(l)}, d, pathIds, pulse, dim, tint: tint, flow: flow))),
                for (final id in pp.keys)
                  if (_appear(id) > 0 && lay.pos.containsKey(id))
                    Positioned(left: lay.pos[id]!.dx - TreeLayout.nodeW / 2, top: lay.pos[id]!.dy - 58, child: _Node(
                      p: pp[id]!, appear: _appear(id), pulse: pulse, flow: flow,
                      me: id == _me, onPath: pathIds.contains(id) && id != _me, dimmed: dim.contains(id) && !pathIds.contains(id),
                      hurt: hurtIds.contains(id),
                      kin: _me == null || id == _me || _words == null ? null : (Kinship.category(ks[id]!) == 'n' ? null : _words!.short(ks[id]!, max: 18)),
                      kinColor: _me == null ? null : _catColor(d, Kinship.category(ks[id] ?? const [])),
                      onTap: () => _tapPerson(id), onLong: () => personSheet(context, pp[id]!, pp, rels),
                    )),
              ]));
            }),
          )),
          // top bar
          SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(6, 4, 10, 0), child: Row(children: [
            _RoundBtn(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
            const SizedBox(width: 8),
            Expanded(child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: d.surface.withValues(alpha: .86), borderRadius: BorderRadius.circular(99), border: Border.all(color: d.line)),
              child: Row(children: [
                Text('${widget.ch['emoji'] ?? ''}', style: const TextStyle(fontSize: 18, fontFamilyFallback: Fonts.emoji)),
                const SizedBox(width: 8),
                Expanded(child: Text(pick(widget.ch['title']?['n'], widget.ch['title']?['en']), maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: T.label(context, lang: lang, size: 14, w: 700))),
              ]),
            )),
            const SizedBox(width: 8),
            if (steps.isNotEmpty) _RoundBtn(icon: _story ? Icons.account_tree_rounded : Icons.play_circle_rounded, gold: !_story,
                tooltip: S.r(lang, _story ? 'exploreTree' : 'playStory'),
                onTap: () { setState(() { _story = !_story; _playing = false; _me = null; _other = null; }); _go(_story ? 0 : steps.length); }),
            const SizedBox(width: 6),
            _RoundBtn(icon: Icons.center_focus_strong_rounded, onTap: () => _fit(_now)),
          ]))),
          // branches of a big family
          if (_showChips) SafeArea(child: Padding(padding: const EdgeInsets.only(top: 58), child: SizedBox(height: 40, child: ListView(
            scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10),
            children: [
              _BranchChip(label: S.r(lang, 'wholeFamily'), icon: Icons.forest_rounded, on: _branch.isEmpty, onTap: () => _openPath(const [])),
              for (var i = 0; i < _branch.length; i++)
                _BranchChip(label: S.r(lang, 'lineOf').replaceAll('{n}', nameOf(pp[_branch[i]])), icon: Icons.subdirectory_arrow_right_rounded,
                    on: i == _branch.length - 1, onTap: () => _openPath(_branch.sublist(0, i + 1))),
              for (final h in _branch.isEmpty ? _topHeads : TreeLayout.branchHeads(pp, _branch.last))
                _BranchChip(label: S.r(lang, 'lineOf').replaceAll('{n}', nameOf(pp[h])), icon: Icons.account_tree_outlined, on: false,
                    color: pp[h]?['sex'] == 'f' ? d.amethyst : d.sapphire, onTap: () => _openPath([..._branch, h])),
            ],
          )))),
          // bottom panel
          Positioned(left: 0, right: 0, bottom: 0, child: SafeArea(top: false, child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: AnimatedSwitcher(duration: const Duration(milliseconds: 280),
              transitionBuilder: (w, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .15), end: Offset.zero).animate(a), child: w)),
              child: _me != null ? _kinPanel(context, lang, d, ks) : _story ? _storyPanel(context, lang, d) : _hintPanel(context, lang, d)),
          ))),
        ]);
      }))),
    );
  }

  Widget _panel(DC d, {required Widget child, Key? key, Color? tint}) => Container(
        key: key, constraints: const BoxConstraints(maxWidth: 640),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        decoration: BoxDecoration(
          color: Color.alphaBlend((tint ?? d.gold).withValues(alpha: d.dark ? .10 : .06), d.surface).withValues(alpha: .96),
          borderRadius: BorderRadius.circular(22), border: Border.all(color: (tint ?? d.gold).withValues(alpha: .45)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: d.dark ? .5 : .15), blurRadius: 30, offset: const Offset(0, 12))]),
        child: child,
      );

  Widget _storyPanel(BuildContext c, String lang, DC d) {
    final done = _step >= steps.length;
    final s = done ? null : steps[_step];
    return _panel(d, key: ValueKey('story$_step'), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(done ? S.r(lang, 'wholeFamily') : '${_step + 1} / ${steps.length}', style: T.label(c, lang: lang, size: 12.5, color: d.gold, w: 750)),
        const SizedBox(width: 10),
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
            value: (_step + 1) / (steps.length + 1), minHeight: 4, backgroundColor: d.surface2, color: d.gold))),
      ]),
      const SizedBox(height: 10),
      ConstrainedBox(constraints: const BoxConstraints(maxHeight: 120), child: SingleChildScrollView(child: done
          ? Bi(r: widget.ch['intro']?['n'], en: widget.ch['intro']?['en'], gap: 6, style: (r) => T.body(c, regional: r, lang: lang, size: 15))
          : Bi(r: s!['cap']?['n'], en: s['cap']?['en'], gap: 6, style: (r) => T.body(c, regional: r, lang: lang, size: 15.5, w: 500)))),
      if (!done && (s!['refs'] as List?)?.isNotEmpty == true) ...[
        const SizedBox(height: 8),
        SizedBox(height: 36, child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final r in List<String>.from(s['refs'])) Padding(padding: const EdgeInsets.only(right: 8), child: RefChip(r)),
        ])),
      ],
      const SizedBox(height: 10),
      Row(children: [
        _RoundBtn(icon: Icons.skip_previous_rounded, onTap: _step == 0 ? null : () { setState(() => _playing = false); _go(_step - 1, animate: false); }),
        const SizedBox(width: 8),
        _RoundBtn(icon: _playing ? Icons.pause_rounded : Icons.play_arrow_rounded, gold: true, onTap: done ? null : _autoplay),
        const SizedBox(width: 8),
        Expanded(child: done
            ? GoldButton(text: S.r(lang, 'exploreTree'), icon: Icons.account_tree_rounded, onPressed: () { setState(() => _story = false); _go(steps.length); })
            : GoldButton(text: S.r(lang, 'continue'), icon: Icons.arrow_forward_rounded, onPressed: () { setState(() => _playing = false); _go(_step + 1); })),
      ]),
    ]));
  }

  Widget _hintPanel(BuildContext c, String lang, DC d) => _panel(d, key: const ValueKey('hint'), child: Row(children: [
        Icon(Icons.touch_app_rounded, color: d.gold), const SizedBox(width: 12),
        Expanded(child: Text(S.r(lang, 'tapMe'), style: T.body(c, regional: true, lang: lang, size: 14.5))),
      ]));

  Widget _kinPanel(BuildContext c, String lang, DC d, Map<String, List<Map<String, dynamic>>> ks) {
    final me = pp[_me]!;
    final other = _other == null ? null : pp[_other];
    final words = _words;
    final counts = <String, int>{};
    for (final e in ks.entries) { if (e.key != _me) counts.update(Kinship.category(e.value), (v) => v + 1, ifAbsent: () => 1); }
    final otherKs = _other == null ? const <Map<String, dynamic>>[] : ks[_other] ?? const [];
    final otherCat = Kinship.category(otherKs);
    return _panel(d, key: ValueKey('kin$_me$_other'), tint: other != null ? _catColor(d, otherCat) : d.gold, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.star_rounded, color: d.goldStrong, size: 20), const SizedBox(width: 6),
        Expanded(child: Text(nameOf(me), maxLines: 1, overflow: TextOverflow.ellipsis, style: T.title(c, regional: true, lang: lang, size: 18))),
        IconButton(visualDensity: VisualDensity.compact, tooltip: S.r(lang, 'clear'), icon: Icon(Icons.close_rounded, color: d.muted),
            onPressed: () => setState(() { _me = null; _other = null; })),
      ]),
      if (other != null && words != null) ...[
        const SizedBox(height: 4),
        Text.rich(TextSpan(children: [
          TextSpan(text: nameOf(other), style: T.title(c, regional: true, lang: lang, size: 17, color: _catColor(d, otherCat))),
          TextSpan(text: '  →  ', style: T.label(c, lang: lang, color: d.muted)),
          TextSpan(text: otherKs.isEmpty ? _noRel : otherKs.take(2).map(words.word).join(' + '),
              style: T.body(c, regional: true, lang: lang, size: 15.5, w: 650)),
        ])),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          LineButton(text: S.r(lang, 'lifeStory'), icon: Icons.menu_book_rounded, onPressed: () => personSheet(c, other, pp, rels)),
          LineButton(text: S.r(lang, 'makeMe'), icon: Icons.star_outline_rounded, onPressed: () => setState(() { _me = _other; _other = null; })),
        ]),
      ] else ...[
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 6, children: [
          for (final (k, key) in [('b', 'kinBlood'), ('s', 'kinSpouse'), ('i', 'kinInlaw'), ('x', 'kinIllicit')])
            if ((counts[k] ?? 0) > 0) Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: _catColor(d, k), shape: BoxShape.circle)),
              const SizedBox(width: 5),
              Text('${S.r(lang, key)} · ${counts[k]}', style: T.label(c, lang: lang, size: 12.5)),
            ]),
        ]),
        const SizedBox(height: 10),
        LineButton(text: S.r(lang, 'lifeStory'), icon: Icons.menu_book_rounded, onPressed: () => personSheet(c, me, pp, rels)),
      ],
    ]));
  }

}

class _BranchChip extends StatelessWidget {
  final String label; final IconData icon; final bool on; final Color? color; final VoidCallback onTap;
  const _BranchChip({required this.label, required this.icon, required this.on, this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    final c = color ?? d.gold;
    return Padding(padding: const EdgeInsets.only(right: 8), child: Material(color: Colors.transparent, child: InkWell(
      borderRadius: BorderRadius.circular(99), onTap: onTap,
      child: AnimatedContainer(duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: on ? DC.goldFill : Color.alphaBlend(c.withValues(alpha: .14), d.surface.withValues(alpha: .9)),
          borderRadius: BorderRadius.circular(99), border: Border.all(color: on ? DC.goldFill : c.withValues(alpha: .55)),
          boxShadow: on ? [BoxShadow(color: DC.goldFill.withValues(alpha: .45), blurRadius: 12)] : null),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: on ? d.onGold : c), const SizedBox(width: 6),
          Text(label, style: T.label(context, lang: lang, size: 12.5, w: 700, color: on ? d.onGold : d.ink)),
        ]),
      ),
    )));
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon; final VoidCallback? onTap; final bool gold; final String? tooltip;
  const _RoundBtn({required this.icon, this.onTap, this.gold = false, this.tooltip});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    final b = Material(
      color: gold ? DC.goldFill : d.surface.withValues(alpha: .88), shape: CircleBorder(side: BorderSide(color: gold ? Colors.transparent : d.line)),
      child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: SizedBox(width: 46, height: 46,
          child: Icon(icon, color: onTap == null ? d.muted.withValues(alpha: .4) : gold ? d.onGold : d.ink, size: 22))),
    );
    return tooltip == null ? b : Tooltip(message: tooltip!, child: b);
  }
}

// ═════════════════════════════ preview card ═════════════════════════════

/// A living miniature of the tree for the chapter page: branches grow in when it appears, people
/// glow softly. Tap it, or the buttons under it, to open the full tree.
class TreePreview extends StatefulWidget {
  final Map<String, dynamic> ch, fam;
  const TreePreview({super.key, required this.ch, required this.fam});
  @override
  State<TreePreview> createState() => _TreePreviewState();
}

class _TreePreviewState extends State<TreePreview> with TickerProviderStateMixin {
  late final Map<String, Map<String, dynamic>> pp = {for (final p in List<Map<String, dynamic>>.from(widget.ch['people'])) p['id'] as String: p};
  late final List<Map<String, dynamic>> rels = List<Map<String, dynamic>>.from(widget.ch['rels'] ?? const []);
  late final TreeLayout lay = TreeLayout.of(pp, rels);
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  late final AnimationController _f = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  /// Stops of the preview camera: people spread over the tree, oldest generations first.
  late final List<Offset> _tour = () {
    final ids = lay.pos.keys.toList()..sort((a, b) { final g = (lay.gen[a] ?? 0) - (lay.gen[b] ?? 0); return g != 0 ? g : lay.pos[a]!.dx.compareTo(lay.pos[b]!.dx); });
    final n = math.min(8, ids.length);
    return [for (var i = 0; i < n; i++) lay.pos[ids[(i * ids.length / n).floor()]]!];
  }();
  late final AnimationController _pan = AnimationController(vsync: this, duration: Duration(milliseconds: 4200 * math.max(1, _tour.length)));
  late final List<_Link> _links = _linksOf(pp, rels);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) { _c.value = 1; _f.stop(); _pan.stop(); } else { if (_c.value == 0) _c.forward(); if (!_f.isAnimating) { _f.repeat(); _pan.repeat(); } }
  }

  @override
  void dispose() { _c.dispose(); _f.dispose(); _pan.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    final steps = (widget.ch['steps'] as List?)?.isNotEmpty ?? false;
    final gens = (lay.gen.values.fold(0, math.max) + 1).toDouble();
    void open(bool story) => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(builder: (_) => FamilyTreeScreen(ch: widget.ch, fam: widget.fam, story: story)));
    return GlassCard(padding: EdgeInsets.zero, onTap: () => open(steps), child: Column(children: [
      ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), child: SizedBox(height: 230, child: Stack(children: [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0, -.3), radius: 1.1,
            colors: [d.glowB, d.surface.withValues(alpha: 0)])))),
        Positioned.fill(child: IgnorePointer(child: LayoutBuilder(builder: (c, box) {
          // the camera glides slowly over the tree at a size where people read as glowing medallions
          final w = box.maxWidth, h = box.maxHeight;
          final fitS = math.min(w / lay.size.width, h / lay.size.height);
          final s = math.max(fitS, math.min(.36, h / (TreeLayout.rowH * 3.4)));
          return AnimatedBuilder(animation: Listenable.merge([_c, _f, _pan]), builder: (c, _) {
            final spareX = math.max(0.0, lay.size.width * s - w), spareY = math.max(0.0, lay.size.height * s - h);
            final n = math.max(1, _tour.length), seg = _pan.value * n, i = seg.floor() % n;
            if (_tour.isEmpty) return const SizedBox();
            final at = Offset.lerp(_tour[i], _tour[(i + 1) % n], Curves.easeInOutCubic.transform(seg - seg.floor()))!;
            final ox = spareX == 0 ? -(w - lay.size.width * s) / 2 : (at.dx * s - w / 2).clamp(0.0, spareX);
            final oy = spareY == 0 ? -(h - lay.size.height * s) / 2 : (at.dy * s - h / 2).clamp(0.0, spareY);
            return Stack(clipBehavior: Clip.hardEdge, children: [Positioned(left: -ox, top: -oy, width: lay.size.width, height: lay.size.height, child: Transform.scale(scale: s, alignment: Alignment.topLeft, child: Builder(builder: (c) {
          final t = _c.value;
          final tint = {for (final id in pp.keys) id: pp[id]!['sex'] == 'f' ? d.amethyst : d.sapphire};
          final links = _links;
          double at(String id) => ((t - (lay.gen[id] ?? 0) / gens * .6) / .4).clamp(0.0, 1.0);
          return SizedBox.fromSize(size: lay.size, child: CustomPaint(
            painter: _TreePainter(lay, links, {for (final l in links) l.key: Curves.easeOut.transform(at(l.b))}, d, const {}, .5, const {}, tint: tint, flow: _f.value),
            foregroundPainter: _DotsPainter(lay, pp, d, at),
          ));
        })))]);
          });
        }))),
        Positioned(left: 14, top: 12, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: d.surface.withValues(alpha: .85), borderRadius: BorderRadius.circular(99), border: Border.all(color: d.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('${pp.length} ${S.en('people')}', style: T.label(context, lang: lang, size: 12, w: 650)),
            const SizedBox(width: 8), Icon(Icons.account_tree_rounded, size: 14, color: d.gold), const SizedBox(width: 3),
            Text('${gens.toInt()}', style: T.label(context, lang: lang, size: 12, w: 650)),
          ]),
        )),
      ]))),
      Padding(padding: const EdgeInsets.fromLTRB(14, 12, 14, 14), child: Wrap(spacing: 10, runSpacing: 10, children: [
        if (steps) GoldButton(text: S.r(lang, 'playStory'), icon: Icons.play_arrow_rounded, onPressed: () => open(true)),
        LineButton(text: S.r(lang, 'exploreTree'), icon: Icons.account_tree_rounded, onPressed: () => open(false)),
      ])),
    ]));
  }
}

/// Glowing dots for people in the miniature (names would be unreadable at that size).
class _DotsPainter extends CustomPainter {
  final TreeLayout lay; final Map<String, Map<String, dynamic>> pp; final DC d; final double Function(String) at;
  _DotsPainter(this.lay, this.pp, this.d, this.at);
  @override
  void paint(Canvas canvas, Size size) {
    for (final e in lay.pos.entries) {
      final a = at(e.key);
      if (a <= 0) continue;
      final col = pp[e.key]?['sex'] == 'f' ? d.amethyst : d.sapphire;
      final r = TreeLayout.avatarR * Curves.elasticOut.transform(a);
      canvas.drawCircle(e.value, r + 10, Paint()..color = col.withValues(alpha: .25 * a)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
      canvas.drawCircle(e.value, r, Paint()..shader = ui.Gradient.radial(e.value - Offset(r * .3, r * .3), r * 1.3,
          [Color.lerp(col, Colors.white, .4)!, col, Color.lerp(col, Colors.black, .4)!], [0, .55, 1]));
      canvas.drawCircle(e.value, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = d.gold.withValues(alpha: .8 * a));
    }
  }
  @override
  bool shouldRepaint(_DotsPainter o) => true;
}
