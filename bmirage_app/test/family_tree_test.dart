// The family tree's layout and the kinship words, checked on every chapter in every language.
import 'dart:convert';
import 'dart:io';
import 'package:bmirage/data/kinship.dart';
import 'package:bmirage/l10n/strings.dart';
import 'package:bmirage/screens/family_tree.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic load(String l, String n) => jsonDecode(File('assets/data/$l/$n.json').readAsStringSync());

void main() {
  final fam = load('te', 'family');
  for (final ch in List<Map<String, dynamic>>.from(fam['chapters'])) {
    test('${ch['id']}: children sit below their parents and nobody overlaps', () {
      final pp = {for (final p in List<Map<String, dynamic>>.from(ch['people'])) p['id'] as String: p};
      final rels = List<Map<String, dynamic>>.from(ch['rels']);
      final lay = TreeLayout.of(pp, rels);
      expect(lay.pos.length, pp.length);
      for (final p in pp.values) {
        for (final par in [p['father'], p['mother']].whereType<String>().where(pp.containsKey)) {
          expect(lay.pos[p['id']]!.dy, greaterThan(lay.pos[par]!.dy), reason: '${p['id']} under $par');
        }
      }
      final ps = lay.pos.entries.toList();
      for (var i = 0; i < ps.length; i++) {
        for (var j = i + 1; j < ps.length; j++) {
          final a = ps[i].value, b = ps[j].value;
          if ((a.dy - b.dy).abs() < 1) expect((a.dx - b.dx).abs(), greaterThanOrEqualTo(TreeLayout.nodeW - 1), reason: '${ps[i].key} / ${ps[j].key}');
        }
      }
    });
  }

  test('every story step: the growing tree has no overlaps and keeps children below parents', () {
    for (final ch in List<Map<String, dynamic>>.from(fam['chapters'])) {
      final pp = {for (final p in List<Map<String, dynamic>>.from(ch['people'])) p['id'] as String: p};
      final rels = List<Map<String, dynamic>>.from(ch['rels']);
      final full = TreeLayout.of(pp, rels);
      final seen = <String>{};
      for (final s in List<Map<String, dynamic>>.from(ch['steps'] ?? const [])) {
        seen.addAll(List<String>.from(s['show'] ?? const []).where(pp.containsKey));
        final sub = {for (final i in seen) i: pp[i]!};
        final lay = TreeLayout.of(sub, [for (final r in rels) if (seen.contains(r['a']) && seen.contains(r['b'])) r], rows: full.gen);
        expect(lay.pos.keys.toSet(), seen);
        for (final p in sub.values) {
          for (final par in [p['father'], p['mother']].whereType<String>().where(sub.containsKey)) {
            expect(lay.pos[p['id']]!.dy, greaterThan(lay.pos[par]!.dy), reason: '${ch['id']} ${p['id']} under $par');
          }
        }
        final ps = lay.pos.entries.toList();
        for (var i = 0; i < ps.length; i++) {
          for (var j = i + 1; j < ps.length; j++) {
            final a = ps[i].value, b = ps[j].value;
            if ((a.dy - b.dy).abs() < 1) expect((a.dx - b.dx).abs(), greaterThanOrEqualTo(TreeLayout.nodeW - 1), reason: '${ch['id']} ${ps[i].key} / ${ps[j].key}');
          }
        }
      }
    }
  });

  test('branches of big families: smaller than the whole, laid out cleanly', () {
    var split = 0;
    for (final ch in List<Map<String, dynamic>>.from(fam['chapters'])) {
      final pp = {for (final p in List<Map<String, dynamic>>.from(ch['people'])) p['id'] as String: p};
      final rels = List<Map<String, dynamic>>.from(ch['rels']);
      final full = TreeLayout.of(pp, rels);
      void check(List<String> path, int depth) {
        final heads = TreeLayout.branchHeads(pp, path.isEmpty ? null : path.last);
        for (final h in heads) {
          final ids = TreeLayout.branchOf(pp, rels, h);
          expect(ids.length, lessThan(pp.length), reason: '${ch['id']} $h');
          final lay = TreeLayout.of({for (final i in ids) i: pp[i]!}, [for (final r in rels) if (ids.contains(r['a']) && ids.contains(r['b'])) r], rows: full.gen);
          final ps = lay.pos.entries.toList();
          for (var i = 0; i < ps.length; i++) {
            for (var j = i + 1; j < ps.length; j++) {
              final a = ps[i].value, b = ps[j].value;
              if ((a.dy - b.dy).abs() < 1) expect((a.dx - b.dx).abs(), greaterThanOrEqualTo(TreeLayout.nodeW - 1), reason: '${ch['id']} $h ${ps[i].key} / ${ps[j].key}');
            }
          }
          if (depth < 3) check([...path, h], depth + 1);
        }
      }
      if (TreeLayout.branchHeads(pp).length >= 2) split++;
      check(const [], 0);
    }
    expect(split, greaterThan(3));
  });

  test('kinship words: Abraham family from Isaac', () {
    final ch = List<Map<String, dynamic>>.from(fam['chapters']).firstWhere((c) => c['id'] == 'abraham');
    final pp = {for (final p in List<Map<String, dynamic>>.from(ch['people'])) p['id'] as String: p};
    final k = Kinship(pp, List<Map<String, dynamic>>.from(ch['rels']));
    for (final l in [...S.langs, 'en']) {
      final kw = load(l == 'en' ? 'te' : l, 'kinship');
      final w = KinWords(Map<String, dynamic>.from(l == 'en' ? kw['en'] : kw['w']), l);
      final father = w.word(k.kin('isaac', 'abraham').first);
      expect(father, w.w['father'], reason: l);
      expect(w.word(k.kin('isaac', 'isaac').first), w.w['me']);
      // every person gets some word or a family path
      for (final id in pp.keys.where((i) => !i.startsWith('x_'))) {
        for (final t in k.kin('isaac', id)) { expect(w.word(t), isNotEmpty, reason: '$l isaac→$id $t'); }
      }
    }
  });
}
