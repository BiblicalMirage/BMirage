// Animated topic videos (Videos tab): every scene of a topic in every language, and every
// topic in one language, on a small phone with large text, without layout errors.
import 'package:bmirage/data/app_state.dart';
import 'package:bmirage/data/repo.dart';
import 'package:bmirage/l10n/strings.dart';
import 'package:bmirage/screens/topic_show.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/harness.dart';

Future<List<String>> playAll(WidgetTester t, String lang, String topic, int scenes, ReadMode mode) async {
  await t.runAsync(() => TopicShowScreen.loadScript(topic));
  await t.pumpWidget(harness(TopicShowScreen(topicId: topic, autoPlay: false), stateFor(lang, scale: 1.3, mode: mode), dark: true));
  await settle(t);
  await t.pump(const Duration(milliseconds: 100));
  final problems = <String>[];
  for (var i = 0; i < scenes; i++) {
    await t.pump(const Duration(seconds: 5)); // whole entrance animation
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isNotEmpty) {
      await t.drag(sc.first, const Offset(0, -2500), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 300));
    }
    final ex = t.takeException();
    if (ex != null) problems.add('$topic scene ${i + 1}: ${ex.toString().split('\n').take(3).join(' ')}');
    if (i < scenes - 1) {
      await t.tap(find.byIcon(Icons.skip_next_rounded));
      await t.pump(const Duration(milliseconds: 700));
    }
  }
  if (find.text('$scenes / $scenes').evaluate().isEmpty) problems.add('$topic: did not reach the last scene');
  await t.pumpWidget(const SizedBox());
  return problems;
}

void main() {
  setUpAll(loadRealFonts);

  test('the voice reads references in words, in each language', () {
    final ui = S.ui;
    S.ui = 'te';
    expect(spokenRef('Genesis 6:19-20', 'te'), 'ఆదికాండము 6వ అధ్యాయం, 19 నుండి 20 వచనాలు');
    expect(spokenRef('Genesis 7:2', 'ta'), 'ஆதியாகமம் 7ஆம் அதிகாரம், 2ஆம் வசனம்');
    expect(spokenRef('Genesis 7:2-3', 'hi'), 'उत्पत्ति अध्याय 7, पद 2 से 3');
    expect(sideSaying({'te': 'పాఠం', 'en': 'x', 'refs': ['Genesis 7:2-3']}, 1, 'te'), 'కానీ ఆదికాండము 7వ అధ్యాయం, 2 నుండి 3 వచనాలు ప్రకారం: పాఠం');
    expect(sideSaying({'te': 'పాఠం', 'en': 'x', 'refs': <String>[]}, 0, 'te'), startsWith(S.r('te', 'sideA')));
    S.ui = 'en';
    expect(spokenRef('Genesis 6:19-20', 'te'), 'Genesis chapter 6, verses 19 to 20');
    expect(spokenRef('Matthew 1:1-2:3', 'te'), 'Matthew chapter 1, verse 1');
    expect(spokenRef('Psalms 23', 'te'), 'Psalms chapter 23');
    expect(spokenRef('not a ref', 'te'), isNull);
    S.ui = ui;
  });

  test('Videos tab words exist in every language', () {
    for (final k in ['videos', 'videosSub', 'watch', 'nextTopic', 'scenes']) {
      for (final l in S.langs) { expect(S.table(l)?[k], isNotNull, reason: '$k in $l'); }
    }
  });

  for (final lang in S.langs) {
    for (final mode in [ReadMode.both, ReadMode.english]) {
      testWidgets('$lang ${mode.name}: Genesis video plays every scene (340pt, 130% text)', (t) async {
        setPhone(t, const Size(340, 700));
        await warm(t, lang);
        final data = (await t.runAsync(() => Repo.contra(lang)))!;
        final n = (data['items'] as List).where((i) => i['t'] == 'creation').length;
        expect(await playAll(t, lang, 'creation', n + 2, mode), isEmpty);
      });
    }
  }

  testWidgets('with no voice on the phone, the video still plays on by itself', (t) async {
    setPhone(t, const Size(340, 700));
    await warm(t, 'te');
    await t.runAsync(() => TopicShowScreen.loadScript('creation'));
    await t.pumpWidget(harness(const TopicShowScreen(topicId: 'creation'), stateFor('te', scale: 1.3), dark: true));
    await settle(t);
    for (var k = 0; k < 60; k++) { await t.pump(const Duration(seconds: 1)); }
    expect(find.textContaining('1 / '), findsNothing); // moved past the title scene
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('te both: every topic video plays (340pt, 130% text)', (t) async {
    setPhone(t, const Size(340, 700));
    await warm(t, 'te');
    final data = (await t.runAsync(() => Repo.contra('te')))!;
    final problems = <String>[];
    for (final tp in data['topics'] as List) {
      final n = (data['items'] as List).where((i) => i['t'] == tp['id']).length;
      problems.addAll(await playAll(t, 'te', tp['id'], n + 2, ReadMode.both));
    }
    expect(problems, isEmpty);
  });
}
