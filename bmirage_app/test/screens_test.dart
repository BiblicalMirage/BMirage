// Renders every screen in all four languages, in Day and Night, on a small phone with
// large text, scrolls to the bottom, and fails on any layout overflow or exception.
import 'package:bmirage/data/repo.dart';
import 'package:bmirage/main.dart';
import 'package:bmirage/screens/boothulu.dart';
import 'package:bmirage/screens/contra.dart';
import 'package:bmirage/screens/families.dart';
import 'package:bmirage/screens/gospels.dart';
import 'package:bmirage/screens/home.dart';
import 'package:bmirage/screens/onboarding.dart';
import 'package:bmirage/screens/pamphlets.dart';
import 'package:bmirage/screens/search.dart';
import 'package:bmirage/screens/settings.dart';
import 'package:bmirage/l10n/strings.dart';
import 'package:bmirage/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/harness.dart';

Future<Map<String, Widget Function()>> screensFor(WidgetTester t, String lang) async {
  final data = (await t.runAsync(() async => [
        await Repo.contra(lang), await Repo.gospels(lang), await Repo.pamphlets(lang), await Repo.boothulu(lang), await Repo.family(lang),
      ]))!;
  final contra = data[0] as Map<String, dynamic>, gospels = data[1] as Map<String, dynamic>, pam = data[2] as Map<String, dynamic>;
  final booth = data[3] as List, fam = data[4] as Map<String, dynamic>;
  final items = List<Map<String, dynamic>>.from(contra['items']);
  // the longest contradiction: worst case for layout
  final longest = items.reduce((a, b) => a.toString().length >= b.toString().length ? a : b);
  final g = gospels['thomas'] as Map<String, dynamic>;
  final secs = List<Map<String, dynamic>>.from(g['sections']);
  final chs = List<Map<String, dynamic>>.from(fam['chapters']);
  final bigCh = chs.reduce((a, b) => (a['people'] as List).length >= (b['people'] as List).length ? a : b);
  return {
    'onboarding': () => const Onboarding(),
    'shell': () => const Shell(),
    'home': () => const HomeScreen(),
    'contra-topics': () => const ContraTopics(),
    'contra-list': () => ContraList(topicId: contra['topics'][0]['id']),
    'contra-detail': () => ContraDetail(item: longest),
    'gospel-list': () => const GospelList(),
    'gospel-reader': () => const GospelReader(slug: 'thomas', pdfs: {'te': 'gospels/thomas_te.pdf', 'en': 'gospels/thomas_en.pdf'}),
    'gospel-section': () => SectionReader(title: g['te_title'], secs: secs, index: 1),
    'pamphlet-list': () => const PamphletList(),
    'pamphlet': () => PamphletReader(p: Map<String, dynamic>.from(pam['PAMPHLETS'][0])),
    'pamphlet-nt': () => PntReader(pnt: Map<String, dynamic>.from(pam['PNT'])),
    'explicit-list': () => const BoothuluList(),
    'explicit-section': () => BoothuluSection(sec: Map<String, dynamic>.from(booth[0])),
    'explicit-item': () => BoothuluItem(it: Map<String, dynamic>.from(booth[0]['items'][0])),
    'family-list': () => const FamilyList(),
    'family-detail': () => FamilyDetail(ch: bigCh, fam: fam),
    'storybook': () => StoryBook(book: Map<String, dynamic>.from(chs[0]['book']), emoji: '🌳'),
    'search': () => const SearchScreen(),
    'settings': () => const SettingsScreen(),
  };
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('tab bar words fit on one line (340pt phone, 130% text)', (t) async {
    final fails = <String>[];
    for (final lang in S.langs) {
      for (final w in S.nav[lang]!) {
        final tp = TextPainter(textDirection: TextDirection.ltr, textScaler: const TextScaler.linear(1.3),
            text: TextSpan(text: w, style: TextStyle(fontFamily: Fonts.ui, fontFamilyFallback: Fonts.sansFallback(lang), fontSize: 11.5, fontWeight: FontWeight.w700)))..layout();
        if (tp.width > 340 / 5 - 6) fails.add('$lang "$w" ${tp.width.toStringAsFixed(1)}pt');
      }
    }
    expect(fails, isEmpty);
  });

  testWidgets('first launch (no language yet) shows onboarding without errors', (t) async {
    setPhone(t, const Size(340, 700));
    await t.pumpWidget(harness(const Onboarding(), stateFor('te')..lang = null, dark: true));
    await settle(t);
    expect(t.takeException(), isNull);
  });

  for (final lang in ['te', 'kn', 'hi', 'ta']) {
    for (final dark in [false, true]) {
      testWidgets('$lang ${dark ? 'night' : 'day'}: every screen fits a 340pt phone at 130% text', (t) async {
        setPhone(t, const Size(340, 700));
        await warm(t, lang);
        final screens = await screensFor(t, lang);
        final problems = <String>[];
        for (final e in screens.entries) {
          await t.pumpWidget(harness(e.value(), stateFor(lang, scale: 1.3), dark: dark));
          await settle(t);
          if (find.byType(CircularProgressIndicator).evaluate().isNotEmpty) problems.add('${e.key}: still loading');
          for (var i = 0; i < 6; i++) {
            final sc = find.byType(Scrollable);
            if (sc.evaluate().isEmpty) break;
            await t.drag(sc.first, const Offset(0, -900), warnIfMissed: false);
            await settle(t);
          }
          final ex = t.takeException();
          if (ex != null) problems.add('${e.key}: ${ex.toString().split('\n').take(3).join(' ')}');
        }
        await t.pumpWidget(const SizedBox());
        expect(problems, isEmpty);
      });
    }
  }
}
