// Renders every screen in all four languages, in Day and Night, on a small phone with
// large text, scrolls to the bottom, and fails on any layout overflow or exception.
import 'package:bmirage/data/app_state.dart';
import 'package:bmirage/data/repo.dart';
import 'package:bmirage/widgets/ui.dart';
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
import 'package:bmirage/screens/pdfs.dart';
import 'package:bmirage/screens/prophecies.dart';
import 'package:bmirage/screens/prophecy_show.dart';
import 'package:bmirage/screens/simple_contra.dart';
import 'package:bmirage/screens/videos.dart';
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
    'gospel-section': () => SectionReader(title: g['title_r'] ?? g['te_title'], titleEn: g['title'], secs: secs, index: 1),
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
    'videos': () => const VideosScreen(),
    'pdfs': () => const PdfLibrary(),
    'simple-contra': () => const SimpleContra(),
    'prophecies': () => const FailedProphecies(),
    'show': () => const ProphecyShowScreen(autoPlay: false),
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
        if (tp.width > 340 / S.nav[lang]!.length - 6) fails.add('$lang "$w" ${tp.width.toStringAsFixed(1)}pt');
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

  // What the reader picked is what they see.
  const englishUi = ['Question of the day', 'Family tree', 'Why it matters', 'Settings', 'Appearance', 'The question',
    'Marriages & relations', 'Explore', 'Bible Contradictions', 'One passage says', 'Context', 'Text size', 'Reading language'];
  for (final lang in ['te', 'kn', 'hi', 'ta']) {
    for (final mode in [ReadMode.regional, ReadMode.english]) {
      testWidgets('$lang ${mode.name}: only the chosen language is shown', (t) async {
        setPhone(t, const Size(390, 844));
        await warm(t, lang);
        final screens = await screensFor(t, lang);
        final bad = <String>[];
        for (final name in ['home', 'contra-detail', 'family-detail', 'settings', 'pamphlet', 'explicit-item', 'contra-topics', 'gospel-reader', 'gospel-section', 'pdfs', 'simple-contra', 'prophecies', 'show']) {
          await t.pumpWidget(harness(screens[name]!(), stateFor(lang, mode: mode), dark: true));
          await settle(t);
          for (var i = 0; i < 4; i++) {
            final texts = [
              ...t.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? w.textSpan?.toPlainText() ?? ''),
              ...t.widgetList<RichText>(find.byType(RichText)).map((w) => w.text.toPlainText()),
            ];
            for (final x in texts) {
              if (mode == ReadMode.regional && englishUi.any((e) => x.contains(e))) bad.add('$name: "$x"');
              // the hidden gospels are translated: no English sentences in the regional reader
              if (mode == ReadMode.regional && name.startsWith('gospel') && !hasIndic(x) && RegExp(r'[A-Za-z]').allMatches(x).length > 30) {
                bad.add('$name: "${x.length > 40 ? x.substring(0, 40) : x}"');
              }
              if (mode == ReadMode.english && hasIndic(x) && !S.native.values.any((n) => x.startsWith(n)) && !_mostlyLatin(x)) bad.add('$name: "${x.length > 40 ? x.substring(0, 40) : x}"');
            }
            final sc = find.byType(Scrollable);
            if (sc.evaluate().isEmpty) break;
            await t.drag(sc.first, const Offset(0, -700), warnIfMissed: false);
            await settle(t);
          }
        }
        await t.pumpWidget(const SizedBox());
        expect(bad.toSet().toList(), isEmpty);
      });
    }
  }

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

/// English explanations sometimes quote a regional word on purpose; those are fine.
bool _mostlyLatin(String x) {
  final latin = RegExp(r'[A-Za-z]').allMatches(x).length, indic = RegExp(r'[\u0900-\u0DFF]').allMatches(x).length;
  return latin >= indic;
}
