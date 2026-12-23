import 'dart:io';
import 'package:bmirage/data/app_state.dart';
import 'package:bmirage/data/repo.dart';
import 'package:bmirage/theme/app_theme.dart';
import 'package:bmirage/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's real fonts (and Material icons) so layout and screenshots match the phone.
Future<void> loadRealFonts() async {
  final fams = <String, String>{
    'Cormorant': 'CormorantGaramond', 'Inter': 'Inter', 'JetMono': 'JetBrainsMono',
    for (final s in ['Telugu', 'Kannada', 'Devanagari', 'Tamil']) ...<String, String>{'NotoSans$s': 'NotoSans$s', 'NotoSerif$s': 'NotoSerif$s'},
  };
  for (final e in fams.entries) {
    final l = FontLoader(e.key)..addFont(rootBundle.load('assets/fonts/${e.value}.ttf'));
    await l.load();
  }
  // Emoji for screenshots: set EMOJI_FONT to a Noto Color Emoji .ttf (optional).
  final emoji = File(Platform.environment['EMOJI_FONT'] ?? '/private/tmp/claude-502/s/986979610915/scratchpad/emoji/NotoColorEmoji.ttf');
  if (emoji.existsSync()) {
    final l = FontLoader('Noto Color Emoji')..addFont(Future.value(ByteData.view(emoji.readAsBytesSync().buffer)));
    await l.load();
  }
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/development/flutter';
  final icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final l = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
    await l.load();
  }
}

/// Reads every data file for a language before pumping (the real loads use isolates).
Future<void> warm(WidgetTester t, String lang) => t.runAsync(() => Future.wait([
      Repo.hub(lang), Repo.catalog(lang), Repo.contra(lang), Repo.verses(lang), Repo.gospels(lang),
      Repo.pamphlets(lang), Repo.boothulu(lang), Repo.family(lang), Repo.search(lang), Repo.kinship(lang),
    ]));

AppState stateFor(String lang, {double scale = 1.0, ReadMode mode = ReadMode.both}) =>
    AppState()..lang = lang..textScale = scale..setRead(mode);

Widget harness(Widget child, AppState st, {required bool dark}) => AppScope(
      state: st,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark ? DC.night : DC.day, st.lang ?? 'te'),
        home: Builder(builder: (c) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(st.textScale), padding: const EdgeInsets.only(top: 24, bottom: 16)),
          child: child,
        )),
      ),
    );

void setPhone(WidgetTester t, Size logical) {
  t.view.devicePixelRatio = 2.0;
  t.view.physicalSize = logical * 2.0;
  addTearDown(t.view.reset);
}

/// Lets cached data futures (completed on the real event loop) reach the widgets, then lays out.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 3; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await t.pump(const Duration(milliseconds: 40));
  }
}
