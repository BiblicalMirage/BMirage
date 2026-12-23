import 'dart:collection';

/// The website's kinship engine (docs/assets/family.js: kin, path, kword), ported so that tapping a
/// person and choosing "me" gives everyone the same Indian kinship word as on the site: anna, bava,
/// mama, periyappa… The words come from assets/data/LANG/kinship.json, exported from family.js.
class Kinship {
  static const mar = {'wife', 'levirate', 'betrothed', 'concubine'};
  static const cat = {'par': 'b', 'child': 'b', 'sib': 'b', 'gp': 'b', 'gc': 'b', 'ggp': 'b', 'ggc': 'b', 'psib': 'b', 'cousin': 'b', 'sibch': 'b',
    'spouse': 's', 'cowife': 's', 'childsp': 'i', 'sibsp': 'i', 'spp': 'i', 'spsib': 'i', 'psibsp': 'i', 'sexrel': 'x', 'me': 'me'};

  final Map<String, Map<String, dynamic>> pp;
  final List<Map<String, dynamic>> rels;
  final Map<String, List<String>> _kids = {};
  final _sibCache = <String, List<String>>{};

  Kinship(this.pp, this.rels) {
    for (final p in pp.values) {
      for (final k in [p['father'], p['mother']]) {
        if (k is String) (_kids[k] ??= []).add(p['id'] as String);
      }
    }
  }

  String? sx(String? id) => pp[id]?['sex'] as String?;
  List<String> par(String id) => pp[id] == null ? const [] : [pp[id]!['father'], pp[id]!['mother']].whereType<String>().toList();
  List<String> kids(String id) => _kids[id] ?? const [];
  bool sib(String a, String b) {
    final A = pp[a], B = pp[b];
    if (a == b || A == null || B == null) return false;
    return (A['father'] != null && A['father'] == B['father']) || (A['mother'] != null && A['mother'] == B['mother']);
  }
  String? half(String a, String b) {
    final A = pp[a]!, B = pp[b]!;
    if (A['father'] != null && A['father'] == B['father'] && A['mother'] != null && B['mother'] != null && A['mother'] != B['mother']) return 'f';
    if (A['mother'] != null && A['mother'] == B['mother'] && A['father'] != null && B['father'] != null && A['father'] != B['father']) return 'm';
    return null;
  }
  num? _b(String id) { final v = pp[id]?['b']; return v is num ? v : num.tryParse('${v ?? ''}'); }
  bool? older(String a, String b) {
    if (!sib(a, b)) return null;
    final x = _b(a), y = _b(b);
    return x == null || y == null ? null : x < y;
  }
  List<String> sibs(String id) => _sibCache[id] ??= pp.keys.where((o) => sib(id, o)).toList();
  List<({String id, String t})> spouses(String id) => [
        for (final r in rels)
          if (mar.contains(r['t']) && (r['a'] == id || r['b'] == id)) (id: (r['a'] == id ? r['b'] : r['a']) as String, t: r['t'] as String)
      ];

  /// Every kinship token from me to x (most specific first), as on the site.
  List<Map<String, dynamic>> kin(String me, String x) {
    final out = <Map<String, dynamic>>[];
    void add(Map<String, dynamic> t) { if (!out.any((o) => _same(o, t))) out.add(t); }
    if (pp[me] == null || pp[x] == null) return out;
    if (me == x) return [{'k': 'me'}];
    final X = sx(x);
    if (pp[me]!['father'] == x || pp[me]!['mother'] == x) add({'k': 'par', 'sex': X});
    if (pp[x]!['father'] == me || pp[x]!['mother'] == me) add({'k': 'child', 'sex': X});
    if (sib(me, x)) add({'k': 'sib', 'sex': X, 'old': older(x, me), 'half': half(x, me)});
    final direct = out.isNotEmpty;
    for (final r in rels) {
      if (!((r['a'] == me && r['b'] == x) || (r['b'] == me && r['a'] == x))) continue;
      if (mar.contains(r['t'])) { add({'k': 'spouse', 'sex': X, 't': r['t']}); } else { add({'k': 'sexrel', 't': r['t']}); }
    }
    if (sx(me) == 'f' && X == 'f') {
      final mine = spouses(me).map((s) => s.id).toSet();
      if (spouses(x).any((s) => mine.contains(s.id))) add({'k': 'cowife'});
    }
    for (final p in par(me)) {
      if (pp[p] == null) continue;
      final side = sx(p) == 'm' ? 'f' : 'm'; // f = father's side, m = mother's side
      if (pp[p]!['father'] == x || pp[p]!['mother'] == x) add({'k': 'gp', 'side': side, 'sex': X});
      if (sib(p, x)) add({'k': 'psib', 'side': side, 'sex': X, 'old': older(x, p)});
      if (!direct) {
        for (final q in sibs(p)) {
          if (spouses(q).any((s) => s.id == x && s.t != 'concubine')) add({'k': 'psibsp', 'side': side, 'ps': sx(q), 'sex': X});
        }
        for (final q in par(x)) {
          if (sib(p, q)) add({'k': 'cousin', 'cross': sx(p) != sx(q), 'side': side, 'ps': sx(q), 'sex': X, 'ego': sx(me)});
        }
      }
    }
    for (final c in kids(me)) {
      if (pp[x]!['father'] == c || pp[x]!['mother'] == c) add({'k': 'gc', 'via': sx(c), 'sex': X});
      if (spouses(c).any((s) => s.id == x && s.t != 'concubine')) add({'k': 'childsp', 'sex': X});
    }
    for (final s in sibs(me)) {
      if (pp[x]!['father'] == s || pp[x]!['mother'] == s) add({'k': 'sibch', 'ss': sx(s), 'sex': X, 'ego': sx(me)});
      if (spouses(s).any((z) => z.id == x && z.t != 'concubine')) add({'k': 'sibsp', 'ss': sx(s), 'old': older(s, me), 'sex': X});
    }
    for (final sp in spouses(me).where((s) => s.t != 'concubine')) {
      final s = sp.id;
      if (pp[s] == null) continue;
      if (pp[s]!['father'] == x || pp[s]!['mother'] == x) add({'k': 'spp', 'sex': X});
      if (sib(s, x)) add({'k': 'spsib', 'sex': X, 'old': older(x, s), 'ego': sx(me)});
    }
    if (out.isEmpty) { final p = path(me, x); if (p != null) add(p); }
    return out;
  }

  static bool _same(Map a, Map b) => a.length == b.length && a.entries.every((e) => '${b[e.key]}' == '${e.value}');

  List<(String, String)> _nb(String id) => [
        for (final p in par(id)) if (pp[p] != null) (p, sx(p) == 'm' ? 'father' : 'mother'),
        for (final c in kids(id)) (c, sx(c) == 'm' ? 'son' : 'daughter'),
        for (final s in sibs(id)) (s, sx(s) == 'm' ? 'brother' : 'sister'),
        for (final s in spouses(id)) (s.id, sx(s.id) == 'm' ? 'husband' : 'wife'),
      ];

  /// Shortest chain of relations from a to b (breadth first), or null if none within 8 steps.
  Map<String, dynamic>? path(String a, String b) {
    final prev = <String, (String, String)?>{a: null};
    final q = Queue<String>()..add(a);
    while (q.isNotEmpty) {
      final c = q.removeFirst();
      if (c == b) break;
      for (final (n, l) in _nb(c)) {
        if (!prev.containsKey(n)) { prev[n] = (c, l); q.add(n); }
      }
    }
    if (!prev.containsKey(b)) return null;
    final st = <String>[];
    var c = b;
    while (prev[c] != null) { st.insert(0, prev[c]!.$2); c = prev[c]!.$1; }
    if (st.length > 8) return null;
    if (st.length >= 3 && st.every((s) => s == 'father' || s == 'mother')) return {'k': 'ggp', 'n': st.length, 'sex': sx(b), 'steps': st};
    if (st.length >= 3 && st.every((s) => s == 'son' || s == 'daughter')) return {'k': 'ggc', 'n': st.length, 'sex': sx(b), 'steps': st};
    return {'k': 'path', 'steps': st};
  }

  /// People on the shortest family path from a to b (both included).
  List<String> pathIds(String a, String b) {
    final prev = <String, String?>{a: null};
    final q = Queue<String>()..add(a);
    while (q.isNotEmpty) {
      final c = q.removeFirst();
      if (c == b) break;
      for (final (n, _) in _nb(c)) {
        if (!prev.containsKey(n)) { prev[n] = c; q.add(n); }
      }
    }
    if (!prev.containsKey(b)) return const [];
    final ids = <String>[];
    String? c = b;
    while (c != null) { ids.insert(0, c); c = prev[c]; }
    return ids;
  }

  /// Relation colour group: b blood, s spouse, i in-law, x illicit, o other, n none, me.
  static String category(List<Map<String, dynamic>> ks) {
    if (ks.isEmpty) return 'n';
    if (ks.any((t) => t['k'] == 'sexrel')) return 'x';
    final t = ks.first;
    if (t['k'] == 'path') {
      return (t['steps'] as List).every((x) => RegExp('father|mother|son|daughter|brother|sister').hasMatch('$x')) ? 'b' : 'o';
    }
    return cat[t['k']] ?? 'o';
  }
}

/// Kinship words for one language (kword in family.js).
class KinWords {
  final Map<String, dynamic> w;
  final String lang; // 'te' | 'kn' | 'hi' | 'ta' | 'en'
  const KinWords(this.w, this.lang);

  String _s(String k) => '${w[k] ?? ''}';
  String _i(String k, int i) => '${(w[k] as List?)?[i] ?? ''}';
  String _gen(int n) => _s('gen').replaceAll('{n}', '$n');

  String word(Map<String, dynamic> t) {
    final f = t['sex'] == 'f', i = f ? 1 : 0;
    String sibw(String? sex, bool? old) => sex == 'm' ? (old == null ? _s('B') : old ? _s('eB') : _s('yB')) : (old == null ? _s('S') : old ? _s('eS') : _s('yS'));
    String chain(List st) => st.map((s) => _s('$s')).join(' → ');
    switch (t['k']) {
      case 'me': return _s('me');
      case 'par': return f ? _s('mother') : _s('father');
      case 'child': return f ? _s('daughter') : _s('son');
      case 'sib':
        var s = sibw(t['sex'], t['old']);
        if (t['half'] != null) s = '${lang == 'hi' && f ? _s('halfPF') : _s('halfP')}$s (${t['half'] == 'f' ? _s('halfF') : _s('halfM')})';
        return s;
      case 'spouse':
        final tt = t['t'];
        return tt == 'concubine' ? (f ? _s('concF') : _s('concM')) : tt == 'levirate' ? (f ? _s('levF') : _s('levM'))
            : tt == 'betrothed' ? (f ? _s('betF') : _s('betM')) : (f ? _s('wife') : _s('husband'));
      case 'cowife': return _s('cowife');
      case 'sexrel': return _s('${t['t']}');
      case 'gp': return '${(w['gp'] as Map?)?['${t['side']}${f ? 'f' : 'm'}'] ?? ''}';
      case 'gc': return _i('gc', (t['via'] == 'f' ? 2 : 0) + i);
      case 'psib':
        final old = t['old'] as bool?;
        return t['side'] == 'm'
            ? (f ? (old == null ? _s('MZ') : old ? _s('MeZ') : _s('MyZ')) : _s('MB'))
            : (f ? _s('FZ') : (old == null ? _s('FB') : old ? _s('FeB') : _s('FyB')));
      case 'psibsp': return t['side'] == 'm' ? (t['ps'] == 'm' ? _s('MBW') : _s('MZH')) : (t['ps'] == 'm' ? _s('FBW') : _s('FZH'));
      case 'cousin':
        if (lang == 'hi') {
          final base = '${(w['cous'] as Map?)?['${t['side']}${t['ps']}'] ?? ''}';
          return '${base.replaceFirst(RegExp(r'ा$'), f ? 'ी' : 'ा')} ${f ? _s('S') : _s('B')}';
        }
        if (lang == 'en') return t['cross'] == true ? 'cross-cousin (a marriage-cousin in South India)' : 'parallel cousin (counted as a ${f ? 'sister' : 'brother'} in India)';
        if (t['cross'] != true) return sibw(t['sex'], null) + _s('par');
        final cf = w['crossF'], cm = w['crossM'];
        return '${f ? (cf is String ? cf : (cf as Map?)?[t['ego']] ?? '') : (cm as Map?)?[t['ego']] ?? ''}${_s('crossTag')}';
      case 'sibch':
        if (lang == 'hi' || lang == 'en') {
          return _i(t['ss'] == 'm' ? 'sibchB' : 'sibchZ', i) + (lang == 'en' ? (t['ss'] == 'm' ? " (brother's child)" : " (sister's child)") : '');
        }
        return _i(t['ss'] == t['ego'] ? 'sibchP' : 'sibchX', i);
      case 'childsp': return _i('childsp', i);
      case 'sibsp': return t['ss'] == 'm' ? _i('bw', t['old'] == false ? 1 : 0) : _i('sh', t['old'] == false ? 1 : 0);
      case 'spp': return _i('spp', i);
      case 'spsib':
        final y = t['old'] == false ? 1 : 0;
        return t['ego'] == 'm' ? (f ? _i('ws', y) : _i('wb', y)) : (f ? _i('hs', y) : _i('hb', y));
      case 'ggp':
      case 'ggc':
        final n = t['n'] as int;
        final base = _i(t['k'] as String, i);
        return lang == 'en' ? base + (n > 3 ? ' ×${n - 2}' : '') : '$base${n > 3 ? _gen(n) : ''} (${chain(t['steps'] as List)})';
      case 'path': return chain(t['steps'] as List);
    }
    return '';
  }

  /// Short label for a chip: no brackets, long chains shortened (kwClean + relTxt on the site).
  String short(List<Map<String, dynamic>> ks, {int max = 24}) {
    String clean(Map<String, dynamic> t) {
      var s = word(t);
      if (t['k'] == 'path') { final p = s.split(' → '); if (p.length > 2) s = '…→ ${p.sublist(p.length - 2).join(' → ')}'; }
      return s.replaceAll(RegExp(r' \(.*?\)'), '');
    }
    final s = ks.take(2).map(clean).join(' + ');
    final ch = s.runes.toList();
    return ch.length > max ? '${String.fromCharCodes(ch.take(max - 1))}…' : s;
  }
}
