// Phone-size screenshots with the real fonts, for visual review of colours and type.
// Refresh with: flutter test test/golden_test.dart --update-goldens
@Tags(['golden'])
library;

import 'package:bmirage/data/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'screens_test.dart' show screensFor;
import 'support/harness.dart';

void main() {
  setUpAll(loadRealFonts);
  const shots = {
    'te': ['shell', 'contra-detail', 'family-detail', 'storybook', 'settings', 'onboarding', 'gospel-reader', 'pdfs', 'explicit-list'],
    'ta': ['home', 'contra-list', 'pamphlet'],
    'hi': ['gospel-section', 'explicit-item', 'search'],
    'kn': ['family-list', 'gospel-reader', 'contra-topics'],
    'en': ['home', 'contra-detail'],
  };
  for (final lang in shots.keys) {
    for (final dark in [true, false]) {
      testWidgets('$lang ${dark ? 'night' : 'day'} screenshots', (t) async {
        setPhone(t, const Size(390, 844));
        final dl = lang == 'en' ? 'te' : lang;
        await warm(t, dl);
        final screens = await screensFor(t, dl);
        for (final name in shots[lang]!) {
          await t.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: harness(screens[name]!(), stateFor(dl, mode: lang == 'en' ? ReadMode.english : lang == 'te' ? ReadMode.regional : ReadMode.both), dark: dark)));
          await settle(t);
          await expectLater(find.byKey(const ValueKey('shot')), matchesGoldenFile('goldens/${lang}_${dark ? 'night' : 'day'}_$name.png'));
        }
      });
    }
  }
}
