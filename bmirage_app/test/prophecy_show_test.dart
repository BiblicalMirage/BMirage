// The prophecy presentation and the two new home tabs: every slide in every language,
// on a small phone with large text, regional and English; and the script's data is complete.
import 'package:bmirage/data/app_state.dart';
import 'package:bmirage/data/law_verses.dart';
import 'package:bmirage/data/law_vs_life.dart';
import 'package:bmirage/data/prophecy_show.dart';
import 'package:bmirage/data/repo.dart';
import 'package:bmirage/l10n/strings.dart';
import 'package:bmirage/screens/pamphlets.dart';
import 'package:bmirage/screens/prophecies.dart';
import 'package:bmirage/screens/prophecy_show.dart';
import 'package:bmirage/screens/simple_contra.dart';
import 'dart:io';
import 'package:bmirage/widgets/pdf_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/harness.dart';

void main() {
  setUpAll(loadRealFonts);

  testWidgets('script: every sentence in all languages, every question exists', (t) async {
    final bad = <String>[];
    void check(String where, Tx? m) {
      if (m == null) return;
      for (final l in ['en', ...S.langs]) {
        if ((m[l] ?? '').trim().isEmpty) bad.add('$where: missing $l');
      }
    }
    for (final e in ProphecyShow.labels.entries) { check('label ${e.key}', e.value); }
    for (var i = 0; i < ProphecyShow.slides.length; i++) {
      final s = ProphecyShow.slides[i];
      check('slide $i h', s.h); check('slide $i b', s.b); check('slide $i stamp', s.stamp);
      if (s.kind != 'item' && s.h == null) bad.add('slide $i: no heading');
    }
    for (final lang in S.langs) {
      final data = (await t.runAsync(() => Repo.contra(lang)))!;
      final ids = {for (final i in data['items'] as List) i['id']};
      final want = {
        ...ProphecyShow.checked,
        ...ProphecyShow.slides.where((s) => s.item != null).map((s) => s.item!),
        ...FailedProphecies.groups.expand((g) => g.$2),
      };
      for (final id in want) { if (!ids.contains(id)) bad.add('$lang: no question $id'); }
      final direct = (data['items'] as List).cast<Map<String, dynamic>>().where(isDirect).length;
      if (direct < 300) bad.add('$lang: only $direct direct contradictions');
    }
    final ids = <String>{};
    for (final c in LawVsLife.cases) {
      if (!ids.add(c.id)) bad.add('law ${c.id}: duplicate id');
      check('law ${c.id} title', c.t); check('law ${c.id} rule', c.rule); check('law ${c.id} did', c.did);
      if (c.ruleRefs.isEmpty || c.didRefs.isEmpty) bad.add('law ${c.id}: no references');
      for (final r in [...c.ruleRefs, ...c.didRefs]) {
        for (final l in ['en', ...S.langs]) { if ((LawVerses.text[r]?[l] ?? '').trim().isEmpty) bad.add('law ${c.id}: no $l text for $r'); }
      }
      if (!LawVsLife.groups.any((g) => g.id == c.g)) bad.add('law ${c.id}: unknown group ${c.g}');
    }
    for (final g in LawVsLife.groups) { check('law group ${g.id}', g.name); }
    if (LawVsLife.cases.length < 30) bad.add('only ${LawVsLife.cases.length} law cases');
    for (final k in ['lawVsLife', 'verseVsVerse', 'ruleSays', 'butDid', 'lawBroken', 'simpleContra', 'failedProph', 'claim', 'inContext', 'research', 'showTitle', 'showSub', 'replay', 'checked', 'fulfilledClaim',
      'propOT', 'propNTclaim', 'propNTfail', 'bothCant', 'simpleContraSub', 'failedPropSub', 'prophecies', 'watchShow']) {
      for (final l in S.langs) { if (S.table(l)?[k] == null) bad.add('string $k missing in $l'); }
    }
    expect(bad, isEmpty);
  });

  for (final lang in S.langs) {
    for (final mode in [ReadMode.both, ReadMode.english]) {
      testWidgets('$lang ${mode.name}: every slide plays without layout errors (340pt, 130% text)', (t) async {
        setPhone(t, const Size(340, 700));
        await warm(t, lang);
        await t.pumpWidget(harness(const ProphecyShowScreen(autoPlay: false), stateFor(lang, scale: 1.3, mode: mode), dark: true));
        await settle(t);
        final problems = <String>[];
        for (var i = 0; i < ProphecyShow.slides.length; i++) {
          await t.pump(const Duration(seconds: 6)); // whole entrance animation
          final sc = find.byType(Scrollable);
          if (sc.evaluate().isNotEmpty) {
            await t.drag(sc.first, const Offset(0, -1500), warnIfMissed: false);
            await t.pump(const Duration(milliseconds: 300));
          }
          final ex = t.takeException();
          if (ex != null) problems.add('slide ${i + 1}: ${ex.toString().split('\n').take(3).join(' ')}');
          if (i < ProphecyShow.slides.length - 1) {
            await t.tap(find.byIcon(Icons.skip_next_rounded));
            await t.pump(const Duration(milliseconds: 700));
          }
        }
        expect(find.text('${ProphecyShow.slides.length} / ${ProphecyShow.slides.length}'), findsOneWidget);
        await t.pumpWidget(const SizedBox());
        expect(problems, isEmpty);
      });
    }
  }

  for (final lang in S.langs) {
    for (final mode in [ReadMode.both, ReadMode.english]) {
      testWidgets('$lang ${mode.name}: every law-vs-life card fits (340pt, 130% text), then verse mode', (t) async {
        setPhone(t, const Size(340, 700));
        await warm(t, lang);
        await t.pumpWidget(harness(const SimpleContra(), stateFor(lang, scale: 1.3, mode: mode), dark: true));
        await settle(t);
        final n = LawVsLife.cases.length;
        final problems = <String>[];
        for (var i = 0; i < n; i++) {
          for (var k = 0; k < 12; k++) { await t.pump(const Duration(milliseconds: 100)); }
          final ex = t.takeException();
          if (ex != null) problems.add('card ${i + 1}: ${ex.toString().split('\n').take(3).join(' ')}');
          if (i < n - 1) await t.tap(find.byIcon(Icons.chevron_right_rounded).last);
        }
        expect(find.text('$n / $n'), findsOneWidget);
        // switch to verse vs verse
        await t.tap(find.textContaining(S.r(lang, 'verseVsVerse')).first);
        for (var k = 0; k < 15; k++) { await t.pump(const Duration(milliseconds: 100)); }
        expect(find.textContaining('1 / '), findsOneWidget);
        expect(find.text('$n / $n'), findsNothing);
        final ex = t.takeException();
        if (ex != null) problems.add('verse mode: $ex');
        await t.pumpWidget(const SizedBox());
        expect(problems, isEmpty);
      });
    }
  }

  for (final lang in S.langs) {
    for (final mode in [ReadMode.both, ReadMode.english]) {
      testWidgets('$lang ${mode.name}: the short pamphlets exist and open (340pt, 130% text)', (t) async {
        setPhone(t, const Size(340, 700));
        await warm(t, lang);
        final data = (await t.runAsync(() => Repo.pamphlets(lang)))!;
        final ps = [for (final p in List<Map<String, dynamic>>.from(data['PAMPHLETS'])) if (p['category'] == 'short') p];
        expect(ps.map((p) => p['id']).toSet(), {'short_contradictions', 'short_law', 'short_relations'});
        expect((data['PCATS'] as List).first['id'], 'short');
        final problems = <String>[];
        for (final p in ps) {
          for (final pt in p['points'] as List) {
            for (final l in ['en', 'te']) {
              for (final g in pt['verses'][l] as List) {
                if (!(g['v'] as List).any((v) => '${v[1]}'.trim().isNotEmpty)) problems.add('${p['id']}: no $l text for ${g['ref']}');
              }
            }
          }
          await t.pumpWidget(harness(PamphletReader(p: p), stateFor(lang, scale: 1.3, mode: mode), dark: false));
          await settle(t);
          await t.drag(find.byType(Scrollable).first, const Offset(0, -20000), warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 500));
          final ex = t.takeException();
          if (ex != null) problems.add('${p['id']}: $ex');
        }
        await t.pumpWidget(const SizedBox());
        expect(problems, isEmpty);
      });
    }
  }

  testWidgets('every pamphlet PDF the app links to exists on the site', (t) async {
    final docs = Directory('../docs');
    if (!docs.existsSync()) return; // CI checks out the whole repo; skip when run elsewhere
    final missing = <String>[];
    for (final lang in S.langs) {
      final data = (await t.runAsync(() => Repo.pamphlets(lang)))!;
      final ids = [for (final p in data['PAMPHLETS'] as List) '${p['id']}', 'nt_original'];
      for (final id in ids) {
        for (final kind in ['r', 'en']) {
          final url = pamphletPdf(lang, id, kind);
          final local = '../docs/${url.replaceFirst('https://biblicalmirage.github.io/BMirage/', '')}';
          if (!File(local).existsSync()) missing.add(url);
        }
      }
    }
    expect(missing, isEmpty);
  });

  testWidgets('direct contradictions: swipe through cards and filter by topic', (t) async {
    setPhone(t, const Size(340, 700));
    await warm(t, 'te');
    await t.pumpWidget(harness(const SimpleContra(), stateFor('te', scale: 1.3), dark: false));
    await settle(t);
    for (var i = 0; i < 5; i++) {
      await t.tap(find.byIcon(Icons.chevron_right_rounded).last);
      for (var k = 0; k < 15; k++) { await t.pump(const Duration(milliseconds: 100)); }
    }
    expect(find.textContaining('6 / '), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
