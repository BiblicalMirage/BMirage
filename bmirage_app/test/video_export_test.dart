// 1080p video export: every scene and part of the Genesis video draws in a 360 × 640 frame
// (shown at 3× = 1080 × 1920) without overflow, in every language; and on a phone without
// the encoder (tests, iPhone) the export screen says so instead of failing.
import 'package:bmirage/data/app_state.dart';
import 'package:bmirage/data/repo.dart';
import 'package:bmirage/l10n/strings.dart';
import 'package:bmirage/screens/topic_show.dart';
import 'package:bmirage/screens/video_export.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/harness.dart';

void main() {
  setUpAll(loadRealFonts);

  for (final lang in S.langs) {
    for (final mode in [ReadMode.both, ReadMode.english]) {
      testWidgets('$lang ${mode.name}: every Genesis video frame fits 1080×1920', (t) async {
        setPhone(t, const Size(videoW, videoH));
        await warm(t, lang);
        final data = (await t.runAsync(() => Repo.contra(lang)))!;
        final script = (await t.runAsync(() => TopicShowScreen.loadScript('creation')))!;
        final topic = (data['topics'] as List).cast<Map<String, dynamic>>().firstWhere((x) => x['id'] == 'creation');
        final items = (data['items'] as List).cast<Map<String, dynamic>>().where((i) => i['t'] == 'creation').toList();
        final problems = <String>[];
        // a fake time line: every part 4 s long
        var ms = 0;
        final scenes = <VScene>[];
        for (var i = 0; i < items.length + 2; i++) {
          final parts = narrationParts(topic, items, script, i, lang);
          final start = ms; final segs = <VSeg>[];
          for (var p = 0; p < parts.length; p++) { segs.add(VSeg(i, p, parts[p], null, ms, 4000)); ms += 4000; }
          scenes.add(VScene(i, start, ms, segs));
        }
        for (final sc in scenes) {
          for (final seg in sc.parts) {
            for (final at in [seg.start + 200, seg.start + 3900]) {
              await t.pumpWidget(harness(VideoFrame(topic: topic, items: items, script: script, m: momentAt(scenes, at), total: at / ms, lang: lang),
                  stateFor(lang, mode: mode), dark: true));
              await t.pump();
              final ex = t.takeException();
              if (ex != null) problems.add('scene ${sc.index} part ${seg.part}: ${ex.toString().split('\n').take(2).join(' ')}');
            }
          }
        }
        await t.pumpWidget(const SizedBox());
        expect(problems, isEmpty);
      });
    }
  }

  testWidgets('without the Android encoder the export screen explains instead of failing', (t) async {
    setPhone(t, const Size(340, 700));
    await warm(t, 'te');
    await t.runAsync(() => TopicShowScreen.loadScript('creation'));
    await t.pumpWidget(harness(const VideoExportScreen(topicId: 'creation', question: 1), stateFor('te'), dark: true));
    await settle(t);
    for (var k = 0; k < 10; k++) { await t.pump(const Duration(milliseconds: 200)); }
    expect(find.text(S.r('te', 'videoAndroid')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('export words exist in every language', () {
    for (final k in ['saveVideo', 'thisQuestion', 'wholeTopic', 'makingVoice', 'drawingVideo', 'savingVideo', 'videoSaved', 'videoAndroid', 'cancel', 'close', 'minutes', 'videoFailed']) {
      for (final l in S.langs) { expect(S.table(l)?[k], isNotNull, reason: '$k in $l'); }
    }
  });
}
