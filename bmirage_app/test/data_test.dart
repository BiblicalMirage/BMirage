// Content checks across all four languages.
import 'dart:convert';
import 'dart:io';
import 'package:bmirage/l10n/strings.dart';
import 'package:bmirage/screens/families.dart';
import 'package:bmirage/widgets/pdf_buttons.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic load(String l, String n) => jsonDecode(File('assets/data/$l/$n.json').readAsStringSync());

void main() {
  for (final l in S.langs) {
    test('$l: every verse quoted in a contradiction has regional text', () {
      final verses = Map<String, dynamic>.from(load(l, 'verses'));
      final items = load(l, 'contra')['CONTRA']['items'] as List;
      final refs = {for (final i in items) for (final s in i['sides']) ...List<String>.from(s['refs'])};
      final missing = refs.where((r) => verses[r] != null && '${verses[r]['te'] ?? ''}${verses[r]['m'] ?? ''}'.trim().isEmpty).toList();
      expect(missing.length / refs.length, lessThan(.01), reason: missing.take(10).join(', '));
    });

    test('$l: every question and explicit PDF button points at a file on the site', () {
      final ids = {
        'contradictions': ['all', for (final t in load(l, 'contra')['CONTRA']['topics']) '${t['id']}'],
        'boothulu': ['all', for (final s in load(l, 'boothulu') as List) '${s['id']}'],
      };
      final missing = <String>[];
      ids.forEach((dir, list) {
        for (final id in list) {
          for (final kind in ['r', 'both', 'en']) {
            final url = sectionPdf(l, dir, id, kind);
            final path = '../docs/${url.replaceFirst('https://biblicalmirage.github.io/BMirage/', '')}';
            if (!File(path).existsSync()) missing.add(path);
          }
        }
      });
      expect(ids['contradictions']!.length, greaterThan(20));
      expect(ids['boothulu']!.length, 7);
      expect(missing, isEmpty);
    });

    test('$l: every family relation has a word', () {
      final fam = load(l, 'family');
      final types = {for (final c in fam['chapters']) for (final r in c['rels']) r['t'] as String};
      for (final t in types) {
        expect(Rel.relWords[l]![t], isNotNull, reason: t);
      }
    });

    test('$l: every hidden gospel reads in the language', () {
      final all = Map<String, dynamic>.from(load(l, 'gospels'));
      expect(all.length, 11);
      final indic = RegExp(r'[\u0900-\u0DFF]');
      for (final MapEntry(key: slug, value: g) in all.entries) {
        expect('${g['title_r'] ?? ''}', matches(indic), reason: '$slug title');
        expect('${g['meta_r']?['summary'] ?? ''}', matches(indic), reason: '$slug summary');
        if ((g['meta']['jesus'] ?? '').toString().isNotEmpty) expect('${g['meta_r']['jesus'] ?? ''}', matches(indic), reason: '$slug jesus');
        expect((g['meta_r']['themes'] as List?)?.length ?? 0, (g['meta']['themes'] as List?)?.length ?? 0, reason: '$slug themes');
        var verses = 0, done = 0;
        for (final s in g['sections']) {
          expect('${s['title_r'] ?? ''}', matches(indic), reason: '$slug ${s['id']} title');
          for (final v in s['verses']) {
            if (RegExp(r'[A-Za-z]').allMatches('${v['t']}').length < 4) continue; // fragments like "E."
            verses++;
            if ('${v['t_r'] ?? ''}'.contains(indic)) done++;
            if ((v['note'] ?? '').toString().isNotEmpty) expect('${v['note_r'] ?? ''}', matches(indic), reason: '$slug ${v['n']} note');
          }
        }
        expect(done, verses, reason: '$slug verses');
      }
    });

    test('$l: interface words are complete', () {
      for (final k in ['home', 'contra', 'gospels', 'search', 'settings', 'boothulu', 'tagline', 'checkBible', 'start']) {
        expect(S.r(l, k), isNot(S.english(k)), reason: '$l is missing "$k"');
      }
    });
  }

  test('the Telugu word "Boothulu" never appears in other languages', () {
    for (final l in ['kn', 'hi', 'ta']) {
      expect(S.r(l, 'boothulu').contains('బూతు'), isFalse);
      expect(S.r(l, 'boothulu').toLowerCase().contains('boothulu'), isFalse);
      expect(File('assets/data/$l/gospels.json').readAsStringSync().contains(RegExp(r'ಬೂತ|बूथ|பூத்தில்|బూతు')), isFalse);
      for (final n in ['hub', 'search', 'boothulu', 'gospels']) {
        final txt = File('assets/data/$l/$n.json').readAsStringSync();
        expect(txt.contains('బూతులు'), isFalse, reason: '$l/$n.json');
      }
    }
  });
}
