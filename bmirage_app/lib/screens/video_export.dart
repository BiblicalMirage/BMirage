import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../data/app_state.dart';
import '../data/narrator.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/live_emoji.dart';
import '../widgets/page.dart';
import '../widgets/stick.dart';
import '../widgets/story.dart';
import '../widgets/ui.dart';
import 'contra.dart';
import 'topic_show.dart';

/// Size of one video frame in logical pixels; drawn at 3× = 1080 × 1920.
const videoW = 360.0, videoH = 640.0, videoScale = 3.0, videoFps = 24;

/// One spoken part of the video.
class VSeg {
  final int scene, part; final String text; final String? wav; final int start, dur;
  const VSeg(this.scene, this.part, this.text, this.wav, this.start, this.dur);
}

/// One scene of the video (title, a question, or the end card) on the time line.
class VScene {
  final int index, start, end; final List<VSeg> parts;
  const VScene(this.index, this.start, this.end, this.parts);
}

/// What one frame shows: the scene, the part being read and how far along it is.
class VMoment {
  final VScene scene; final int ms; final VSeg? seg;
  const VMoment(this.scene, this.ms, this.seg);
  double get sceneT => (ms - scene.start) / 1000;
  double get sincePart => seg == null ? 0 : (ms - seg!.start) / 1000;
  double get partProgress => seg == null ? 0 : ((ms - seg!.start) / seg!.dur).clamp(0.0, 1.0);
  int get part => seg?.part ?? -1;
}

VMoment momentAt(List<VScene> scenes, int ms) {
  final sc = scenes.lastWhere((s) => s.start <= ms, orElse: () => scenes.first);
  VSeg? seg;
  for (final p in sc.parts) { if (p.start <= ms) seg = p; }
  return VMoment(sc, ms, seg);
}

double _ease(double v, [Curve c = Curves.easeOutCubic]) => c.transform(v.clamp(0.0, 1.0));

// ───────────────────────── one frame ─────────────────────────

/// A frame of the 1080p video (360 × 640 logical): header, stick-figure stage with a live
/// emoji sticker, the question, the card for the part being read (swinging in in 3D) and
/// subtitles that light up as the voice reads them.
class VideoFrame extends StatelessWidget {
  final Map<String, dynamic> topic; final List<Map<String, dynamic>> items; final Map<String, dynamic> script;
  final VMoment m; final double total; final String lang;
  const VideoFrame({super.key, required this.topic, required this.items, required this.script, required this.m, required this.total, required this.lang});

  int get _count => items.length + 2;

  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    final accent = dataColor(context, topic['color'], fallback: d.gold);
    final loop = (m.ms / 2600) % 1;
    final i = m.scene.index;
    final fade = _ease(m.sceneT / .45);
    final caption = m.seg?.text ?? '';
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Container(
        width: videoW, height: videoH, color: d.bg,
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _Stars(loop: (m.ms / 9000) % 1, color: d.ink))),
          Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text('${topic['icon'] ?? ''}', style: const TextStyle(fontSize: 16, fontFamilyFallback: Fonts.emoji)), const SizedBox(width: 6),
              Expanded(child: Text(pick(topic['title_te'], topic['title_en']), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: T.label(context, lang: lang, size: 12, color: accent, w: 700))),
              Text('Biblical Mirage', style: T.label(context, lang: lang, size: 11, color: d.gold, w: 700)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(borderRadius: BorderRadius.circular(2), child: LinearProgressIndicator(minHeight: 3, value: total, color: accent, backgroundColor: d.line)),
            const SizedBox(height: 8),
            Expanded(child: Opacity(opacity: fade, child: i == 0 ? _title(context, d, accent, loop)
                : i >= _count - 1 ? _end(context, d, accent) : _question(context, d, accent, loop))),
            const SizedBox(height: 8),
            _Caption(text: caption, progress: m.partProgress, color: accent, lang: lang),
          ])),
        ]),
      ),
    );
  }

  Widget _title(BuildContext c, DC d, Color accent, double loop) {
    final v = _ease(m.sceneT / 1.4, Curves.easeOutBack);
    return Column(children: [
      const Spacer(),
      SizedBox(width: 200, height: 200, child: Stack(alignment: Alignment.center, children: [
        CustomPaint(size: const Size(200, 200), painter: _Rings(loop: loop, color: accent)),
        Transform.scale(scale: .4 + .6 * v, child: LiveEmoji('${topic['icon'] ?? '📖'}', size: 110, progress: (m.ms / 2200) % 1)),
      ])),
      const SizedBox(height: 18),
      Transform(alignment: Alignment.center, transform: Matrix4.identity()..setEntry(3, 2, .002)..rotateX((1 - _ease(m.sceneT / 1.2)) * 1.2),
          child: Text(pick(topic['title_te'], topic['title_en']), textAlign: TextAlign.center, style: T.display(c, regional: S.ui != 'en', lang: lang, size: 30))),
      const SizedBox(height: 10),
      Container(height: 3, width: 140 * _ease(m.sceneT / 1.6), color: accent),
      const SizedBox(height: 12),
      Badge2('${items.length} ${S.r(lang, 'scenes')}', color: accent, icon: Icons.movie_creation_outlined),
      const Spacer(),
    ]);
  }

  Widget _end(BuildContext c, DC d, Color accent) {
    final v = _ease(m.sceneT / 1.0, Curves.easeOutBack);
    return Column(children: [
      const Spacer(),
      Transform.scale(scale: .5 + .5 * v, child: ClipOval(child: Image.asset('assets/icon.jpg', width: 120, height: 120, fit: BoxFit.cover))),
      const SizedBox(height: 18),
      Text(S.r(lang, 'checkBible'), textAlign: TextAlign.center, style: T.display(c, regional: S.ui != 'en', lang: lang, size: 26)),
      const SizedBox(height: 16),
      Text('Biblical Mirage', style: T.title(c, regional: false, lang: lang, size: 22, color: d.gold)),
      const SizedBox(height: 4),
      Text('biblicalmirage.github.io/BMirage', style: T.label(c, lang: lang, size: 13, color: d.muted, w: 600)),
      const Spacer(),
    ]);
  }

  /// What each part of this question is about, so the right card shows.
  List<String> _kinds(Map<String, dynamic> it, int nParts) {
    final n = (it['sides'] as List).length;
    if (script[it['id']] is Map && nParts == 5) return ['hook', 'side0', n >= 2 ? 'side1' : 'odd', 'why', 'q'];
    return ['hook', for (var k = 0; k < n; k++) 'side$k', 'why', 'q'];
  }

  Widget _question(BuildContext c, DC d, Color accent, double loop) {
    final it = items[m.scene.index - 1];
    final k = it['k'] as String; final kc = Kinds.color(c, k);
    if (hasStory(it['id'] as String?) && script[it['id']] is Map) return _story(c, d, accent, it, k, kc);
    final kinds = _kinds(it, narrationParts(topic, items, script, m.scene.index, lang).length);
    final kind = m.part < 0 ? 'hook' : kinds[m.part.clamp(0, kinds.length - 1)];
    final emo = questionEmoji(script, it);
    final cur = emo[(m.part < 0 ? 0 : m.part).clamp(0, emo.length - 1)];
    final sw = math.sin(loop * 2 * math.pi);
    final flip = _ease(m.sincePart / .5);
    final sides = List<Map<String, dynamic>>.from(it['sides']);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Badge2(Kinds.label(lang, k), color: kc, icon: Kinds.icons[k]), const Spacer(),
        Text('#${m.scene.index}', style: T.label(c, lang: lang, size: 14, color: accent, w: 800)),
      ]),
      SizedBox(height: 150, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: Transform(alignment: Alignment.bottomCenter, transform: Matrix4.identity()..setEntry(3, 2, .0014)..rotateX(.16)..rotateY(.07 * sw),
            child: CustomPaint(painter: StickArt(action: stickAction(it), t: _ease(m.sceneT / 4.2, Curves.linear), loop: loop, ink: d.ink, accent: kc,
                gold: d.gold, ruby: d.ruby, blue: d.sapphire, green: d.emerald)))),
        Positioned(right: 0, top: 2 + 4 * sw, child: Transform(alignment: Alignment.center,
            transform: Matrix4.identity()..setEntry(3, 2, .002)..rotateY((1 - flip) * math.pi / 2),
            child: Opacity(opacity: flip, child: LiveEmoji(cur, size: 66, progress: (m.ms / 2000) % 1)))),
      ])),
      const SizedBox(height: 4),
      SizedBox(height: 60, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: SizedBox(width: videoW - 32,
          child: Text(pick(it['title_te'], it['title_en']), style: T.display(c, regional: S.ui != 'en', lang: lang, size: kind == 'hook' ? 23 : 20))))),
      const SizedBox(height: 8),
      Expanded(child: _card(c, d, kind, it, sides, accent, kc)),
    ]);
  }

  /// Story mode: a full cartoon acting out what the voice says; the words are in the subtitles.
  Widget _story(BuildContext c, DC d, Color accent, Map<String, dynamic> it, String k, Color kc) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Row(children: [
      Badge2(Kinds.label(lang, k), color: kc, icon: Kinds.icons[k]), const Spacer(),
      Text('#${m.scene.index}', style: T.label(c, lang: lang, size: 14, color: accent, w: 800)),
    ]),
    const SizedBox(height: 6),
    SizedBox(height: 50, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: SizedBox(width: videoW - 32,
        child: Text(pick(it['title_te'], it['title_en']), style: T.display(c, regional: S.ui != 'en', lang: lang, size: 20))))),
    const SizedBox(height: 8),
    Expanded(child: Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: accent.withValues(alpha: .5), width: 1.2),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: .25), blurRadius: 18)]),
      child: CustomPaint(painter: StoryPainter(id: it['id'] as String, part: m.part, s: m.sincePart, dur: (m.seg?.dur ?? 8000) / 1000, clock: m.ms / 1000,
          ink: d.ink, gold: d.gold, ruby: d.ruby, blue: d.sapphire, green: d.emerald)),
    )),
  ]);

  /// The card for the part being read, swinging in in 3D from its side.
  Widget _card(BuildContext c, DC d, String kind, Map<String, dynamic> it, List<Map<String, dynamic>> sides, Color accent, Color kc) {
    final v = _ease(m.sincePart / .75, Curves.easeOutBack);
    Widget fit(Widget w) => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topCenter, child: SizedBox(width: videoW - 32, child: w));
    Widget card(Color tint, IconData icon, String label, String? r, String? en, {List<String> refs = const []}) => GlassCard(tint: tint, padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [Icon(icon, size: 18, color: tint), const SizedBox(width: 8),
            Expanded(child: Text(label, style: T.label(c, lang: lang, size: 13, color: tint, w: 700)))]),
          const SizedBox(height: 8),
          Text(pick(r, en), style: T.body(c, regional: S.ui != 'en', lang: lang, size: 16, w: 500)),
          if (refs.isNotEmpty) ...[const SizedBox(height: 8), Wrap(spacing: 6, runSpacing: 6, children: [for (final x in refs) Badge2(x, color: d.gold, icon: Icons.menu_book_rounded)])],
        ]));
    Widget swing(int dx, Widget w) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform(
        alignment: dx < 0 ? Alignment.centerLeft : dx > 0 ? Alignment.centerRight : Alignment.topCenter,
        transform: Matrix4.identity()..setEntry(3, 2, .0016)..rotateY(dx * (1 - v) * 1.1)..rotateX(dx == 0 ? -(1 - v) * .9 : 0), child: w));
    Widget side(int s) {
      final sd = sides[s.clamp(0, sides.length - 1)];
      return card(s.isEven ? d.gold : d.ruby, s.isEven ? Icons.looks_one_rounded : Icons.looks_two_rounded, S.r(lang, s.isEven ? 'sideA' : 'sideB'),
          sd['te'], sd['en'], refs: List<String>.from(sd['refs'] ?? const []));
    }
    switch (kind) {
      case 'hook':
        return Center(child: swing(0, Transform.scale(scale: 1 + .04 * math.sin(m.sincePart * 3), child: Icon(Kinds.icons[it['k']], size: 90, color: kc.withValues(alpha: .85)))));
      case 'why':
        return fit(swing(0, card(accent, Icons.lightbulb_rounded, S.r(lang, 'explanation'), it['ex_te'], it['ex_en'])));
      case 'q':
        return fit(swing(0, card(kc, Icons.help_rounded, S.r(lang, 'question'), it['q_te'], it['q_en'])));
      case 'odd':
        return fit(swing(1, side(0)));
      default:
        final s = int.tryParse(kind.substring(4)) ?? 0;
        final vs = _ease(m.sincePart / .6, Curves.elasticOut);
        return fit(Column(mainAxisSize: MainAxisSize.min, children: [
          if (s > 0) ...[
            Opacity(opacity: .55, child: Transform.scale(scale: .92, child: side(s - 1))),
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Transform(alignment: Alignment.center,
                transform: Matrix4.identity()..setEntry(3, 2, .004)..rotateY(m.sincePart * 2.4)..scale(.4 + .6 * vs),
                child: Container(width: 50, height: 50, alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: d.ruby.withValues(alpha: .18), border: Border.all(color: d.ruby, width: 2),
                        boxShadow: [BoxShadow(color: d.ruby.withValues(alpha: .5), blurRadius: 20)]),
                    child: Text('VS', style: TextStyle(color: d.ruby, fontWeight: FontWeight.w900, fontSize: 16))))),
          ],
          swing(s.isEven ? -1 : 1, side(s)),
        ]));
    }
  }
}

/// Subtitles: the part being read, the words already spoken in full colour.
class _Caption extends StatelessWidget {
  final String text; final double progress; final Color color; final String lang;
  const _Caption({required this.text, required this.progress, required this.color, required this.lang});
  @override
  Widget build(BuildContext context) {
    final n = (text.length * progress).round().clamp(0, text.length);
    final base = T.body(context, regional: S.ui != 'en', lang: lang, size: 16, w: 600);
    return Container(
      height: 128, padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: .5))),
      child: text.isEmpty ? const SizedBox() : FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topLeft, child: SizedBox(width: videoW - 32 - 28,
          child: Text.rich(TextSpan(children: [
            TextSpan(text: text.substring(0, n), style: base.copyWith(color: Colors.white)),
            TextSpan(text: text.substring(n), style: base.copyWith(color: Colors.white.withValues(alpha: .45))),
          ])))),
    );
  }
}

class _Stars extends CustomPainter {
  final double loop; final Color color;
  _Stars({required this.loop, required this.color});
  @override
  void paint(Canvas c, Size s) {
    final r = math.Random(7);
    for (var k = 0; k < 60; k++) {
      final x = r.nextDouble() * s.width, y = r.nextDouble() * s.height, ph = r.nextDouble();
      final a = .15 + .5 * (.5 + .5 * math.sin((loop + ph) * 2 * math.pi));
      c.drawCircle(Offset(x, y), .6 + r.nextDouble() * 1.2, Paint()..color = color.withValues(alpha: a * .6));
    }
  }
  @override
  bool shouldRepaint(_Stars o) => o.loop != loop;
}

class _Rings extends CustomPainter {
  final double loop; final Color color;
  _Rings({required this.loop, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero); final r = size.shortestSide / 2;
    canvas.drawCircle(c, r * .55, Paint()..color = color.withValues(alpha: .14));
    for (var k = 0; k < 3; k++) {
      final p = (loop + k / 3) % 1;
      canvas.drawCircle(c, r * (.5 + .5 * p), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = color.withValues(alpha: (1 - p) * .6));
    }
  }
  @override
  bool shouldRepaint(_Rings o) => o.loop != loop;
}

// ───────────────────────── export screen ─────────────────────────

/// Makes a 1080 × 1920 MP4 of a topic video (or one question of it) with the narration,
/// saves it to the gallery (Movies › BiblicalMirage) and offers to share it.
class VideoExportScreen extends StatefulWidget {
  final String topicId; final int? question; // 1-based question number, or null for the whole topic
  const VideoExportScreen({super.key, required this.topicId, this.question});
  @override
  State<VideoExportScreen> createState() => _VideoExportScreenState();
}

class _VideoExportScreenState extends State<VideoExportScreen> {
  static const _ch = MethodChannel('bmirage/video');
  final _frameKey = GlobalKey();
  Map<String, dynamic> _topic = const {};
  List<Map<String, dynamic>> _items = const [];
  Map<String, dynamic> _script = const {};
  List<VScene> _scenes = const [];
  VMoment? _m;
  int _total = 1;
  String _stage = 'makingVoice';
  double _progress = 0;
  bool _cancel = false, _started = false;
  String? _error, _uri;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) { _started = true; WidgetsBinding.instance.addPostFrameCallback((_) => _run()); }
  }

  @override
  void dispose() { _cancel = true; super.dispose(); }

  Future<void> _run() async {
    final lang = AppScope.read(context).lang ?? 'te';
    try {
      final r = await Repo.contra(lang);
      _script = await TopicShowScreen.loadScript(widget.topicId);
      final topics = List<Map<String, dynamic>>.from(r['topics']);
      _topic = topics.firstWhere((t) => t['id'] == widget.topicId, orElse: () => const {});
      _items = List<Map<String, dynamic>>.from(r['items']).where((i) => i['t'] == widget.topicId).toList();
      final count = _items.length + 2;
      final which = widget.question == null ? [for (var i = 0; i < count; i++) i] : [widget.question!, count - 1];

      // 1. read every part into a WAV file and lay out the time line
      final scenes = <VScene>[]; var t = 0; var n = 0;
      final allParts = which.fold<int>(0, (a, i) => a + narrationParts(_topic, _items, _script, i, lang).where((p) => p.trim().isNotEmpty).length);
      for (final i in which) {
        final start = t; t += 500;
        final segs = <VSeg>[];
        final parts = narrationParts(_topic, _items, _script, i, lang);
        for (var p = 0; p < parts.length; p++) {
          if (parts[p].trim().isEmpty) continue;
          if (_cancel) return;
          final res = await _ch.invokeMapMethod<String, dynamic>('synth', {'text': parts[p], 'lang': Narrator.locale(lang), 'id': 'v${n++}', 'rate': .95});
          final ms = (res?['ms'] as num?)?.toInt() ?? 0;
          final dur = ms > 300 ? ms : (parts[p].length * 70).clamp(1800, 20000);
          segs.add(VSeg(i, p, parts[p], ms > 300 ? res!['path'] as String : null, t, dur));
          t += dur + 380;
          setState(() => _progress = n / allParts);
        }
        t += i == count - 1 ? 1800 : 900;
        scenes.add(VScene(i, start, t, segs));
      }
      _scenes = scenes; _total = t;

      // 2. encode: audio first, then every frame
      await _ch.invokeMethod('begin', {
        'segments': [for (final s in scenes) for (final p in s.parts) if (p.wav != null) {'path': p.wav, 'start': p.start}],
        'totalMs': t, 'width': (videoW * videoScale).round(), 'height': (videoH * videoScale).round(), 'fps': videoFps,
      });
      setState(() { _stage = 'drawingVideo'; _progress = 0; });
      final frames = (t * videoFps / 1000).ceil();
      for (var f = 0; f < frames; f++) {
        if (_cancel) { await _ch.invokeMethod('cancel'); return; }
        setState(() { _m = momentAt(_scenes, (f * 1000 / videoFps).round()); _progress = f / frames; });
        await WidgetsBinding.instance.endOfFrame;
        final boundary = _frameKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await boundary.toImage(pixelRatio: videoScale);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
        img.dispose();
        await _ch.invokeMethod('frame', {'rgba': bytes!.buffer.asUint8List()});
      }
      setState(() { _stage = 'savingVideo'; _progress = 1; });
      final name = 'BiblicalMirage_${widget.topicId}${widget.question == null ? '' : '_${widget.question}'}_${DateTime.now().millisecondsSinceEpoch ~/ 1000}.mp4';
      final res = await _ch.invokeMapMethod<String, dynamic>('end', {'name': name});
      if (mounted) setState(() { _uri = res?['uri'] as String?; _stage = 'videoSaved'; });
    } on MissingPluginException {
      if (mounted) setState(() => _error = 'videoAndroid');
    } on PlatformException {
      if (mounted) setState(() => _error = 'videoFailed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    final done = _uri != null;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarField(child: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), child: Column(children: [
        Row(children: [
          IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip, icon: Icon(Icons.close_rounded, color: d.ink), onPressed: () => Navigator.of(context).maybePop()),
          Expanded(child: Text(S.r(lang, 'saveVideo'), style: T.title(context, regional: S.ui != 'en', lang: lang, size: 18))),
        ]),
        const SizedBox(height: 8),
        // the frame being drawn (the real 1080 × 1920 picture is taken from this)
        Expanded(child: Center(child: FittedBox(child: RepaintBoundary(key: _frameKey, child: SizedBox(width: videoW, height: videoH,
            child: _m == null ? Container(color: d.bg, child: Center(child: CircularProgressIndicator(color: d.gold)))
                : VideoFrame(topic: _topic, items: _items, script: _script, m: _m!, total: _m!.ms / _total, lang: lang)))))),
        const SizedBox(height: 14),
        if (_error != null)
          Text(S.r(lang, _error!), textAlign: TextAlign.center, style: T.body(context, regional: S.ui != 'en', lang: lang, size: 15, color: d.ruby))
        else ...[
          Text(S.r(lang, _stage), style: T.label(context, lang: lang, size: 14, color: done ? d.emerald : d.ink, w: 650)),
          const SizedBox(height: 8),
          if (!done) ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(minHeight: 6, value: _progress, color: d.gold, backgroundColor: d.line)),
          if (!done) Padding(padding: const EdgeInsets.only(top: 6), child: Text('${(_progress * 100).round()}%', style: T.label(context, lang: lang, size: 12, color: d.muted))),
        ],
        const SizedBox(height: 12),
        Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 10, children: [
          if (done) GoldButton(text: S.r(lang, 'share'), icon: Icons.share_rounded, onPressed: () => _ch.invokeMethod('share', {'uri': _uri})),
          LineButton(text: done || _error != null ? S.r(lang, 'close') : S.r(lang, 'cancel'), icon: done ? Icons.check_rounded : Icons.close_rounded,
              onPressed: () { _cancel = true; Navigator.of(context).maybePop(); }),
        ]),
      ])))),
    );
  }
}
