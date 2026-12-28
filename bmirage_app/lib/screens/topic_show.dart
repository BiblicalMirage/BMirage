import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../data/app_state.dart';
import '../data/law_verses.dart';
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
import 'video_export.dart';

/// Animated video of one contradictions topic (Genesis, Exodus, …): a title scene, then one
/// scene per question — a drawing for its kind, the two passages sliding in against each other,
/// why it matters and the question — then an end scene. Built from the app's own data, so every
/// topic and every language works with no video files.
class TopicShowScreen extends StatefulWidget {
  final String topicId; final String? startId; final bool autoPlay;
  const TopicShowScreen({super.key, required this.topicId, this.startId, this.autoPlay = true});

  static final _scripts = <String, Future<Map<String, dynamic>>>{};

  /// Natural narration for a topic (`assets/narration/<topic>.json`); empty when not written yet.
  static Future<Map<String, dynamic>> loadScript(String topic) => _scripts[topic] ??= rootBundle.loadString('assets/narration/$topic.json')
      .then((j) => Map<String, dynamic>.from(jsonDecode(j) as Map)).catchError((_) => <String, dynamic>{});
  @override
  State<TopicShowScreen> createState() => _TopicShowScreenState();
}

class _TopicShowScreenState extends State<TopicShowScreen> with TickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this)..addStatusListener((s) { if (s == AnimationStatus.completed && !_speaking) _next(); });
  late final _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();
  late bool _playing = widget.autoPlay;
  int _i = 0;
  Future<Map<String, dynamic>>? _data;
  Map<String, dynamic> _topic = const {};
  Map<String, dynamic>? _nextTopic;
  List<Map<String, dynamic>> _items = const [];
  bool _speaking = false; // while the voice reads, the scene waits for it
  int _token = 0;         // which scene's narration is current
  int? _part;             // part being read (null: no voice, everything shows on its timer)
  int _scriptPart = 0;    // which part of the script is being read (picks the reaction emoji)
  Map<String, dynamic> _script = const {}; // natural narration, by question id (assets/narration/<topic>.json)
  final _partWatch = Stopwatch(); // time since the voice started the current part (drives story cartoons)

  int get _count => _items.length + 2; // title + questions + end

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_data == null) {
      final lang = AppScope.of(context).lang!;
      _data = Future.wait([Repo.contra(lang), TopicShowScreen.loadScript(widget.topicId)]).then((all) {
        final r = all[0];
        _script = all[1];
        final topics = List<Map<String, dynamic>>.from(r['topics']);
        final ti = topics.indexWhere((t) => t['id'] == widget.topicId);
        _topic = ti < 0 ? const {} : topics[ti];
        _nextTopic = ti >= 0 && ti + 1 < topics.length ? topics[ti + 1] : null;
        _items = List<Map<String, dynamic>>.from(r['items']).where((i) => i['t'] == widget.topicId).toList();
        final start = widget.startId == null ? 0 : _items.indexWhere((i) => i['id'] == widget.startId) + 1;
        if (mounted) WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _go(start < 0 ? 0 : start); });
        return r;
      });
    }
  }

  @override
  void dispose() { _token++; Narrator.stop(); _clock.dispose(); _loop.dispose(); super.dispose(); }

  /// Reading time grows with the text on screen.
  Duration _dur(int i) {
    if (i == 0) return const Duration(seconds: 9);
    if (i == _count - 1) return const Duration(seconds: 6);
    final it = _items[i - 1];
    var n = '${pick(it['title_te'], it['title_en'])}${pick(it['ex_te'], it['ex_en'])}${pick(it['q_te'], it['q_en'])}'.length;
    for (final sd in (it['sides'] as List)) { n += pick(sd['te'], sd['en']).length; }
    return Duration(milliseconds: (5000 + n * 50).clamp(9000, 32000));
  }

  void _go(int i) {
    setState(() { _i = i.clamp(0, _count - 1); _part = null; _scriptPart = 0; });
    _clock.duration = _dur(_i);
    _hush();
    if (_playing && _i != _count - 1) { _clock.forward(from: 0); _narrate(); } else { _clock.value = 0; }
  }

  /// The words read aloud for a scene, in the reading language, part by part:
  /// title, each passage, why it matters, the question.
  List<String> _parts(int i, String lang) => narrationParts(_topic, _items, _script, i, lang);

  Map<String, dynamic>? _scriptFor(int i) {
    if (i <= 0 || i >= _count - 1) return null;
    final sc = _script[_items[i - 1]['id']];
    return sc is Map ? Map<String, dynamic>.from(sc) : null;
  }

  /// Emoji stickers for a question: the script's, or ones that fit its stick-figure scene.
  List<String> _emoji(Map<String, dynamic> it) => questionEmoji(_script, it);

  /// Reads the scene aloud; the next scene starts when the voice finishes. With no voice
  /// the scene timer moves on as before.
  Future<void> _narrate() async {
    if (!Narrator.on) return;
    final tok = ++_token; final lang = AppScope.read(context).lang ?? 'te';
    setState(() { _speaking = true; _part = -1; });
    final scripted = _scriptFor(_i) != null;
    final nSides = _i > 0 && _i < _count - 1 ? (_items[_i - 1]['sides'] as List).length : 0;
    // script parts: hook, passage 1, passage 2, why, question → the screen's cards
    int stageOf(int p) => switch (p) { 0 => 0, 1 => 1, 2 => nSides >= 2 ? 2 : 1, 3 => 1 + nSides, _ => 2 + nSides };
    final ok = await Narrator.speakParts(_parts(_i, lang), lang, (p) {
      if (mounted && tok == _token) { _partWatch..reset()..start(); setState(() { _scriptPart = p; _part = scripted ? stageOf(p) : p; }); }
    });
    if (!mounted || tok != _token) return;
    setState(() { _part = ok ? 99 : null; }); // finished: all shown, nothing lit / no voice: timer mode
    if (ok) await Future<void>.delayed(const Duration(milliseconds: 800)); // a breath between scenes
    if (!mounted || tok != _token) return;
    setState(() => _speaking = false);
    if (!_playing) return;
    if (ok || _clock.isCompleted) _next();
  }

  /// 🎬: save this question, or the whole topic, as a 1080p video.
  Future<void> _saveVideo(BuildContext c, String lang) async {
    if (_playing) _toggle();
    final d = DC.of(c);
    final secs = _items.fold<int>(0, (a, it) => a + 40);
    final q = _i > 0 && _i < _count - 1 ? _i : null;
    final pickQ = await showModalBottomSheet<int>(context: c, backgroundColor: d.surface, builder: (s) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 6), child: Text(S.r(lang, 'saveVideo'), style: T.title(s, regional: S.ui != 'en', lang: lang, size: 18))),
      if (q != null) ListTile(leading: Icon(Icons.movie_rounded, color: d.gold), title: Text('${S.r(lang, 'thisQuestion')} #$q', style: T.label(s, lang: lang, size: 15, w: 650)),
          subtitle: Text('1080 × 1920 · ~1 ${S.r(lang, 'minutes')}', style: T.label(s, lang: lang, size: 12, color: d.muted)), onTap: () => Navigator.pop(s, q)),
      ListTile(leading: Icon(Icons.video_library_rounded, color: d.gold), title: Text(S.r(lang, 'wholeTopic'), style: T.label(s, lang: lang, size: 15, w: 650)),
          subtitle: Text('1080 × 1920 · ~${(secs / 60).ceil()} ${S.r(lang, 'minutes')}', style: T.label(s, lang: lang, size: 12, color: d.muted)), onTap: () => Navigator.pop(s, 0)),
      const SizedBox(height: 10),
    ])));
    if (pickQ == null || !c.mounted) return;
    push(c, VideoExportScreen(topicId: widget.topicId, question: pickQ == 0 ? null : pickQ));
  }

  void _hush() { _token++; if (_speaking) setState(() => _speaking = false); Narrator.stop(); }

  void _toggleVoice() {
    setState(() => Narrator.on = !Narrator.on);
    if (!Narrator.on) { _hush(); setState(() => _part = null); if (_playing && _clock.isCompleted) _next(); } else if (_playing) { _narrate(); }
  }

  void _next() { if (_i < _count - 1) { _go(_i + 1); } else { setState(() => _playing = false); } }
  void _prev() => _go(_i - 1);
  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) { if (_i == _count - 1) { _go(0); } else { _clock.forward(); _narrate(); } } else { _clock.stop(); _hush(); }
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarField(child: SafeArea(child: FutureBuilder<Map<String, dynamic>>(future: _data, builder: (c, snap) {
        if (!snap.hasData) return Center(child: CircularProgressIndicator(color: d.gold));
        final accent = dataColor(c, _topic['color'], fallback: d.gold);
        return Column(children: [
          // one bar for the whole video, with a tick per scene
          Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 0), child: AnimatedBuilder(animation: _clock, builder: (c, _) => ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(minHeight: 4, value: (_i + _clock.value) / _count, color: accent, backgroundColor: d.line),
          ))),
          Padding(padding: const EdgeInsets.fromLTRB(4, 2, 8, 0), child: Row(children: [
            IconButton(tooltip: MaterialLocalizations.of(c).closeButtonTooltip, icon: Icon(Icons.close_rounded, color: d.ink), onPressed: () => Navigator.of(c).maybePop()),
            Text('${_topic['icon'] ?? ''}', style: const TextStyle(fontSize: 20, fontFamilyFallback: Fonts.emoji)), const SizedBox(width: 8),
            Expanded(child: Text(pick(_topic['title_te'], _topic['title_en']), maxLines: 1, overflow: TextOverflow.ellipsis,
                style: T.label(c, lang: lang, size: 14, color: accent, w: 700))),
            Text('${_i + 1} / $_count', style: T.label(c, lang: lang, size: 13, color: d.muted, w: 600)),
            IconButton(tooltip: S.r(lang, 'saveVideo'), onPressed: () => _saveVideo(c, lang), icon: Icon(Icons.movie_creation_outlined, color: d.gold)),
            if (_speaking && Narrator.on) AnimatedBuilder(animation: _loop, builder: (c, _) => _Wave(v: _loop.value, color: accent)),
            IconButton(tooltip: Narrator.on ? 'Voice off' : 'Voice on', onPressed: _toggleVoice,
                icon: Icon(Narrator.on ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: Narrator.on ? accent : d.muted)),
          ])),
          Expanded(child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (e) { final v = e.primaryVelocity ?? 0; if (v < -250) { _next(); } else if (v > 250) { _prev(); } },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600), switchInCurve: Curves.easeOutCubic, switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (w, a) => FadeTransition(opacity: a, child: SlideTransition(
                  position: Tween(begin: const Offset(.06, 0), end: Offset.zero).animate(a), child: w)),
              child: KeyedSubtree(key: ValueKey(_i), child: _scene(c, lang, accent)),
            ),
          )),
          Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 12), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton.outlined(tooltip: '‹', onPressed: _i > 0 ? _prev : null,
                style: IconButton.styleFrom(side: BorderSide(color: d.line), minimumSize: const Size(52, 52)), icon: Icon(Icons.skip_previous_rounded, color: d.ink)),
            const SizedBox(width: 18),
            IconButton.filled(tooltip: _playing ? 'Pause' : 'Play', onPressed: _toggle,
                style: IconButton.styleFrom(backgroundColor: DC.goldFill, minimumSize: const Size(64, 64)),
                icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: d.onGold, size: 34)),
            const SizedBox(width: 18),
            IconButton.outlined(tooltip: '›', onPressed: _i < _count - 1 ? _next : null,
                style: IconButton.styleFrom(side: BorderSide(color: d.line), minimumSize: const Size(52, 52)), icon: Icon(Icons.skip_next_rounded, color: d.ink)),
          ])),
        ]);
      }))),
    );
  }

  Widget _scroll(List<Widget> kids) => SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: kids));

  Widget _scene(BuildContext c, String lang, Color accent) {
    final d = DC.of(c);
    if (_i == 0) {
      return _Enter(dur: 3000, builder: (c, t) => _scroll([
        const SizedBox(height: 6),
        Center(child: SizedBox(width: 230, height: 230, child: AnimatedBuilder(animation: _loop, builder: (c, _) => Stack(alignment: Alignment.center, children: [
          CustomPaint(size: const Size(230, 230), painter: _RingsPainter(t: t, loop: _loop.value, color: accent)),
          Transform.scale(scale: Curves.elasticOut.transform(_seg(t, .05, .6, curve: Curves.linear)) * (1 + .04 * math.sin(_loop.value * 2 * math.pi)),
              child: Text('${_topic['icon'] ?? ''}', style: const TextStyle(fontSize: 84, fontFamilyFallback: Fonts.emoji))),
        ])))),
        const SizedBox(height: 14),
        _rise(_seg(t, .3, .6), Bi(r: _topic['title_te'], en: _topic['title_en'], align: TextAlign.center,
            style: (r) => T.display(c, regional: r, lang: lang, size: 32))),
        const SizedBox(height: 10),
        _rise(_seg(t, .4, .7), Center(child: Container(height: 3, width: 140 * _seg(t, .4, .8), color: accent))),
        const SizedBox(height: 14),
        _rise(_seg(t, .5, .85), Bi(r: _topic['intro_te'], en: _topic['intro_en'], gap: 8,
            style: (r) => T.body(c, regional: r, lang: lang, size: 16.5, color: d.ink))),
        const SizedBox(height: 18),
        _rise(_seg(t, .7, 1), Center(child: Badge2('${_items.length} ${S.r(lang, 'scenes')}', color: accent, icon: Icons.movie_creation_outlined))),
      ]));
    }
    if (_i == _count - 1) {
      return _Enter(dur: 2400, builder: (c, t) => _scroll([
        const SizedBox(height: 30),
        Center(child: Transform.scale(scale: Curves.easeOutBack.transform(_seg(t, 0, .4, curve: Curves.linear)), child: Container(
          width: 110, height: 110,
          decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withValues(alpha: .15), border: Border.all(color: accent, width: 2),
              boxShadow: [BoxShadow(color: accent.withValues(alpha: .4), blurRadius: 30)]),
          child: Icon(Icons.menu_book_rounded, size: 54, color: accent)))),
        const SizedBox(height: 26),
        _rise(_seg(t, .2, .5), Text(S.r(lang, 'checkBible'), textAlign: TextAlign.center,
            style: T.display(c, regional: S.ui != 'en', lang: lang, size: 26))),
        const SizedBox(height: 26),
        _rise(_seg(t, .4, .8), Center(child: Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: [
          GoldButton(text: S.r(lang, 'replay'), icon: Icons.replay_rounded, onPressed: () { setState(() => _playing = true); _go(0); }),
          if (_nextTopic != null) LineButton(text: '${S.r(lang, 'nextTopic')} ${_nextTopic!['icon'] ?? ''}', icon: Icons.skip_next_rounded,
              onPressed: () => Navigator.of(c).pushReplacement(MaterialPageRoute(builder: (_) => TopicShowScreen(topicId: _nextTopic!['id'])))),
        ]))),
      ]));
    }

    final it = _items[_i - 1];
    final k = it['k'] as String; final kc = Kinds.color(c, k);
    if (hasStory(it['id'] as String?) && _scriptFor(_i) != null) return _story(c, lang, accent, it, k, kc);
    final sides = List<Map<String, dynamic>>.from(it['sides']);
    final ex = pick(it['ex_te'], it['ex_en']), q = pick(it['q_te'], it['q_en']);
    // With the voice on, each part appears when it is read and glows while it is read;
    // otherwise parts come in on the scene timer.
    Widget stage(int idx, double tv, Widget w, Color? glow, {int dx = 0}) {
      if (_part == null) return dx == 0 ? _rise(tv, w) : _slideX(tv, dx, w);
      return _Reveal(show: _part! >= idx, lit: _part == idx, glow: glow ?? accent, dx: dx, child: w);
    }
    return _Enter(dur: 4200, builder: (c, t) => _scroll([
      _rise(_seg(t, 0, .15), Row(children: [
        Expanded(child: Align(alignment: Alignment.centerLeft, child: Badge2(Kinds.label(lang, k), color: kc, icon: Kinds.icons[k]))),
        Text('#$_i', style: T.label(c, lang: lang, size: 14, color: accent, w: 800)),
      ])),
      const SizedBox(height: 6),
      // a stick-figure scene acting out the question
      SizedBox(height: 150, width: double.infinity, child: AnimatedBuilder(animation: _loop, builder: (c, _) {
        final sw = math.sin(_loop.value * 2 * math.pi);
        final emo = _emoji(it);
        final cur = emo[(_part == null ? 0 : _scriptPart.clamp(0, emo.length - 1))];
        return Stack(clipBehavior: Clip.none, children: [
          // the stage, gently tilted in 3D
          Positioned.fill(child: Transform(alignment: Alignment.bottomCenter,
            transform: Matrix4.identity()..setEntry(3, 2, .0014)..rotateX(.16)..rotateY(.07 * sw),
            child: CustomPaint(painter: StickArt(action: stickAction(it), t: t, loop: _loop.value, ink: d.ink, accent: kc,
                gold: d.gold, ruby: d.ruby, blue: d.sapphire, green: d.emerald)))),
          // the reaction sticker flips to a new emoji with each part of the story
          Positioned(right: 0, top: 0, child: Transform.translate(offset: Offset(0, 4 * sw), child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 650),
            transitionBuilder: (w, a) => AnimatedBuilder(animation: a, child: w, builder: (c, w) => Transform(alignment: Alignment.center,
                transform: Matrix4.identity()..setEntry(3, 2, .002)..rotateY((1 - a.value) * math.pi / 2), child: Opacity(opacity: a.value, child: w))),
            child: KeyedSubtree(key: ValueKey(cur), child: Opacity(opacity: _seg(t, .1, .35), child: LiveEmoji(cur, size: 64))),
          ))),
        ]);
      })),
      const SizedBox(height: 6),
      stage(0, _seg(t, .08, .3), Bi(r: it['title_te'], en: it['title_en'], style: (r) => T.display(c, regional: r, lang: lang, size: 25)), null),
      const SizedBox(height: 14),
      for (var s = 0; s < sides.length; s++) ...[
        if (s > 0) _clash(_part == null ? _seg(t, .4 + s * .1, .58 + s * .1) : (_part! >= 1 + s ? 1 : 0), d),
        stage(1 + s, _seg(t, .2 + s * .2, .45 + s * .2), _Side(side: sides[s],
            color: s.isEven ? d.gold : d.ruby, label: S.r(lang, s.isEven ? 'sideA' : 'sideB'), icon: s.isEven ? Icons.looks_one_rounded : Icons.looks_two_rounded),
            s.isEven ? d.gold : d.ruby, dx: s.isEven ? -1 : 1),
      ],
      if (ex.trim().isNotEmpty) ...[
        const SizedBox(height: 14),
        stage(1 + sides.length, _seg(t, .62, .82), GlassCard(tint: accent, padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(Icons.lightbulb_rounded, color: accent, size: 18), const SizedBox(width: 8),
            Expanded(child: Text(S.r(lang, 'explanation'), style: T.label(c, lang: lang, size: 13, color: accent, w: 700)))]),
          const SizedBox(height: 8),
          Bi(r: it['ex_te'], en: it['ex_en'], gap: 6, style: (r) => T.body(c, regional: r, lang: lang, size: 15.5)),
        ])), accent),
      ],
      if (q.trim().isNotEmpty) ...[
        const SizedBox(height: 12),
        stage(2 + sides.length, _seg(t, .78, 1), GlassCard(tint: kc, padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.help_rounded, color: kc), const SizedBox(width: 10),
          Expanded(child: Bi(r: it['q_te'], en: it['q_en'], gap: 8, style: (r) => T.title(c, regional: r, lang: lang, size: 17))),
        ])), kc),
      ],
      const SizedBox(height: 8),
      _rise(_seg(t, .85, 1), Align(alignment: Alignment.centerRight, child: TextButton.icon(
        onPressed: () { if (_playing) _toggle(); push(c, ContraDetail(item: it)); },
        icon: Icon(Icons.menu_book_rounded, size: 16, color: d.gold),
        label: Text(S.r(lang, 'readVerses'), style: T.label(c, lang: lang, size: 13.5, color: d.gold, w: 650))))),
    ]));
  }

  /// Story mode: a cartoon acts out what the voice says, with the spoken words underneath.
  /// With the voice off, the five parts share the scene timer.
  Widget _story(BuildContext c, String lang, Color accent, Map<String, dynamic> it, String k, Color kc) {
    final d = DC.of(c);
    final parts = _parts(_i, lang);
    return Padding(padding: const EdgeInsets.fromLTRB(18, 10, 18, 4), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Align(alignment: Alignment.centerLeft, child: Badge2(Kinds.label(lang, k), color: kc, icon: Kinds.icons[k]))),
        Text('#$_i', style: T.label(c, lang: lang, size: 14, color: accent, w: 800)),
      ]),
      const SizedBox(height: 8),
      Bi(r: it['title_te'], en: it['title_en'], style: (r) => T.display(c, regional: r, lang: lang, size: 22)),
      const SizedBox(height: 10),
      Expanded(child: AnimatedBuilder(animation: Listenable.merge([_loop, _clock]), builder: (c, _) {
        int part; double s, dur;
        if (_part == null) { // timer mode
          final total = (_clock.duration?.inMilliseconds ?? 20000) / 1000;
          final x = (_clock.value * 5).clamp(0.0, 4.999);
          part = x.floor(); dur = total / 5; s = (x - part) * dur;
        } else {
          part = _part! < 0 ? -1 : _part! > 4 ? 99 : _scriptPart;
          s = _partWatch.elapsedMilliseconds / 1000;
          dur = part >= 0 && part < parts.length ? (parts[part].length / 14).clamp(3.0, 30.0) : 8;
        }
        final shown = part >= 0 && part < parts.length ? parts[part] : '';
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: accent.withValues(alpha: .5), width: 1.2),
                boxShadow: [BoxShadow(color: accent.withValues(alpha: .22), blurRadius: 18)]),
            child: CustomPaint(painter: StoryPainter(id: it['id'] as String, part: part, s: s, dur: dur, clock: _loop.lastElapsedDuration == null ? 0 : _loop.lastElapsedDuration!.inMilliseconds / 1000,
                ink: d.ink, gold: d.gold, ruby: d.ruby, blue: d.sapphire, green: d.emerald)),
          )),
          const SizedBox(height: 10),
          SizedBox(height: 92, child: AnimatedSwitcher(duration: const Duration(milliseconds: 400),
            child: SingleChildScrollView(key: ValueKey(shown), child: Text(shown, textAlign: TextAlign.center,
                style: T.body(c, regional: S.ui != 'en', lang: lang, size: 15.5, w: 500, color: d.ink))))),
        ]);
      })),
      Align(alignment: Alignment.centerRight, child: TextButton.icon(
        onPressed: () { if (_playing) _toggle(); push(c, ContraDetail(item: it)); },
        icon: Icon(Icons.menu_book_rounded, size: 16, color: d.gold),
        label: Text(S.r(lang, 'readVerses'), style: T.label(c, lang: lang, size: 13.5, color: d.gold, w: 650)))),
    ]));
  }

  /// The "VS" between two passages: pops in with a flash.
  Widget _clash(double v, DC d) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [
    Expanded(child: Opacity(opacity: v, child: Divider(color: d.ruby.withValues(alpha: .5)))),
    Transform.scale(scale: .4 + .6 * Curves.elasticOut.transform(v), child: Opacity(opacity: v.clamp(0, 1), child: Container(
      width: 46, height: 46, alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: d.ruby.withValues(alpha: .16), border: Border.all(color: d.ruby, width: 1.6),
          boxShadow: [BoxShadow(color: d.ruby.withValues(alpha: .55 * math.sin(v * math.pi)), blurRadius: 24, spreadRadius: 3)]),
      child: AnimatedBuilder(animation: _loop, builder: (c, _) => Transform(alignment: Alignment.center,
          transform: Matrix4.identity()..setEntry(3, 2, .004)..rotateY(math.sin(_loop.value * 2 * math.pi) * .9),
          child: Text('VS', style: TextStyle(color: d.ruby, fontWeight: FontWeight.w900, fontSize: 15))))))),
    Expanded(child: Opacity(opacity: v, child: Divider(color: d.ruby.withValues(alpha: .5)))),
  ]));
}

/// The words read aloud for scene [i] of a topic video (0 = title, then one per question,
/// last = end), part by part: the natural script when written (hook, passage 1, passage 2,
/// why it matters, question), otherwise built from the question's own text.
List<String> narrationParts(Map<String, dynamic> topic, List<Map<String, dynamic>> items, Map<String, dynamic> script, int i, String lang) {
  final count = items.length + 2;
  String p(Map m, String k) => pick(m['${k}_te'], m['${k}_en']).trim();
  String line(String s) => s.isEmpty ? '' : (RegExp(r'[.?!।]$').hasMatch(s) ? '$s ' : '$s. ');
  if (i == 0) return ['${line(p(topic, 'title'))}${line(p(topic, 'intro'))}${items.length} ${S.r(lang, 'scenes')}.'];
  if (i >= count - 1) return [S.r(lang, 'checkBible')];
  final it = items[i - 1];
  final sc = script[it['id']];
  if (sc is Map) {
    final parts = List<String>.from(sc[S.ui == 'en' ? 'en' : lang] ?? sc['en'] ?? const []);
    if (parts.length == 5) return parts;
  }
  final sides = List<Map<String, dynamic>>.from(it['sides']);
  return [
    line('$i. ${p(it, 'title')}'),
    for (var k = 0; k < sides.length; k++) line(sideSaying(sides[k], k, lang)),
    if (p(it, 'ex').isNotEmpty) line('${S.r(lang, 'explanation')}: ${p(it, 'ex')}') else '',
    if (p(it, 'q').isNotEmpty) line('${S.r(lang, 'question')}: ${p(it, 'q')}') else '',
  ];
}

/// Emoji stickers for a question: the script's, or ones that fit its stick-figure scene.
List<String> questionEmoji(Map<String, dynamic> script, Map<String, dynamic> it) {
  final sc = script[it['id']];
  final e = sc is Map ? List<String>.from(sc['emoji'] ?? const []) : const <String>[];
  return e.isNotEmpty ? e : (stickEmoji[stickAction(it)] ?? const ['🤔']);
}

class _Side extends StatelessWidget {
  final Map<String, dynamic> side; final Color color; final String label; final IconData icon;
  const _Side({required this.side, required this.color, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!;
    final refs = List<String>.from(side['refs'] ?? const []);
    return GlassCard(tint: color, padding: const EdgeInsets.fromLTRB(14, 12, 14, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, size: 18, color: color), const SizedBox(width: 8),
        Expanded(child: Text(label, style: T.label(context, lang: lang, size: 13, color: color, w: 700)))]),
      const SizedBox(height: 8),
      Bi(r: side['te'], en: side['en'], gap: 6, style: (r) => T.body(context, regional: r, lang: lang, size: 15.5, w: 500)),
      if (refs.isNotEmpty) ...[const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 8, children: [for (final r in refs) RefChip(r)])],
    ]));
  }
}

// ───────────────────────── animation helpers ─────────────────────────

double _seg(double t, double a, double b, {Curve curve = Curves.easeOutCubic}) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
Widget _rise(double v, Widget w) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 22 * (1 - v)), child: w));
Widget _slideX(double v, int dir, Widget w) => Opacity(opacity: v, child: Transform.translate(offset: Offset(dir * 60 * (1 - v), 0), child: w));

class _Enter extends StatefulWidget {
  final int dur; final Widget Function(BuildContext, double) builder;
  const _Enter({required this.dur, required this.builder});
  @override
  State<_Enter> createState() => _EnterState();
}

class _EnterState extends State<_Enter> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: Duration(milliseconds: widget.dur))..forward();
  @override
  void dispose() { _a.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: _a, builder: (c, _) => widget.builder(c, _a.value));
}

/// Expanding rings behind the topic's emoji on the title scene.
class _RingsPainter extends CustomPainter {
  final double t, loop; final Color color;
  _RingsPainter({required this.t, required this.loop, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero); final r = size.shortestSide / 2;
    canvas.drawCircle(c, r * .55 * _seg(t, 0, .5), Paint()..color = color.withValues(alpha: .14));
    for (var k = 0; k < 3; k++) {
      final p = (loop + k / 3) % 1;
      canvas.drawCircle(c, r * (.5 + .5 * p), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = color.withValues(alpha: (1 - p) * .6 * t));
    }
    for (var k = 0; k < 8; k++) {
      final a = loop * 2 * math.pi + k * math.pi / 4;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r * .86, 3, Paint()..color = color.withValues(alpha: .8 * t));
    }
  }
  @override
  bool shouldRepaint(_RingsPainter o) => o.t != t || o.loop != loop;
}

/// A part of a scene that appears when the voice reaches it, glows while it is read and
/// scrolls itself into view.
class _Reveal extends StatefulWidget {
  final bool show, lit; final Color glow; final int dx; final Widget child;
  const _Reveal({required this.show, required this.lit, required this.glow, required this.child, this.dx = 0});
  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> {
  @override
  void initState() { super.initState(); if (widget.lit) _focus(); }
  @override
  void didUpdateWidget(_Reveal old) { super.didUpdateWidget(old); if (widget.lit && !old.lit) _focus(); }
  void _focus() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 550), curve: Curves.easeOutCubic, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
  });
  @override
  Widget build(BuildContext context) {
    const dur = Duration(milliseconds: 500);
    return AnimatedOpacity(opacity: widget.show ? 1 : 0, duration: dur, curve: Curves.easeOut, child: TweenAnimationBuilder<double>(
      tween: Tween(end: widget.show ? 0 : 1), duration: const Duration(milliseconds: 700), curve: Curves.easeOutBack,
      // 3D swing: side cards turn in from their side, others tip forward
      builder: (c, v, w) => Transform(alignment: widget.dx < 0 ? Alignment.centerLeft : widget.dx > 0 ? Alignment.centerRight : Alignment.topCenter,
          transform: Matrix4.identity()..setEntry(3, 2, .0016)..rotateY(widget.dx * v * 1.1)..rotateX(widget.dx == 0 ? -v * .9 : 0), child: w),
      child: AnimatedScale(scale: widget.lit ? 1.025 : 1, duration: dur, curve: Curves.easeOutBack, child: AnimatedContainer(
        duration: dur,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: [
          if (widget.lit) BoxShadow(color: widget.glow.withValues(alpha: .45), blurRadius: 22, spreadRadius: 1),
        ]),
        child: widget.child,
      )),
    ));
  }
}

/// Little moving sound bars while the voice speaks.
class _Wave extends StatelessWidget {
  final double v; final Color color;
  const _Wave({required this.v, required this.color});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(left: 8), child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
    for (var k = 0; k < 4; k++) Container(
      width: 3, margin: const EdgeInsets.symmetric(horizontal: 1.2),
      height: 6 + 12 * (.5 + .5 * math.sin(v * 2 * math.pi * 3 + k * 1.3)).abs(),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
    ),
  ]));
}

/// What the voice says before a passage: its reference read out in words, e.g.
/// "Genesis chapter 6, verses 19 to 20 says: …" / "కానీ ఆదికాండము 7వ అధ్యాయం, 2వ వచనం ప్రకారం: …".
/// Falls back to "One passage says" when the passage has no reference.
String sideSaying(Map<String, dynamic> side, int k, String lang) {
  final text = pick(side['te'], side['en']).trim();
  final refs = List<String>.from(side['refs'] ?? const []);
  final spoken = refs.isEmpty ? null : spokenRef(refs.first, lang);
  if (spoken == null) return '${S.r(lang, k.isEven ? 'sideA' : 'sideB')}: $text';
  final l = S.ui == 'en' ? 'en' : lang;
  final but = k > 0;
  return switch (l) {
    'te' => '${but ? 'కానీ ' : ''}$spoken ప్రకారం: $text',
    'kn' => '${but ? 'ಆದರೆ ' : ''}$spoken ಪ್ರಕಾರ: $text',
    'hi' => '${but ? 'लेकिन ' : ''}$spoken के अनुसार: $text',
    'ta' => '${but ? 'ஆனால் ' : ''}$spoken சொல்வது: $text',
    _ => '${but ? 'But ' : ''}$spoken says: $text',
  };
}

/// A Bible reference as it should be read aloud: "Genesis 6:19-20" → "Genesis chapter 6,
/// verses 19 to 20" (and the same in each language, with the book's own name).
/// Returns null when the reference cannot be read.
String? spokenRef(String ref, String lang) {
  final m = RegExp(r'^((?:[123] )?[A-Z][A-Za-z]+(?: of [A-Z][a-z]+)?)\s+(\d+)(?::(\d+)(?:\s*[-–]\s*(\d+)(?::(\d+))?)?)?').firstMatch(ref.trim());
  if (m == null) return null;
  final l = S.ui == 'en' ? 'en' : lang;
  final bi = BibleLinks.books.indexOf(m.group(1)!);
  final names = LawVerses.books[l];
  final book = l == 'en' || names == null || bi < 0 ? m.group(1)! : names[bi];
  final ch = m.group(2)!, v1 = m.group(3);
  // "6:19-20" → verses 19 to 20; "6:19-7:2" → read only the start, to keep it short
  final v2 = m.group(5) == null ? m.group(4) : null;
  if (v1 == null) {
    return switch (l) { 'te' => '$book $chవ అధ్యాయం', 'kn' => '$book $chನೇ ಅಧ್ಯಾಯ', 'hi' => '$book अध्याय $ch', 'ta' => '$book $chஆம் அதிகாரம்', _ => '$book chapter $ch' };
  }
  if (v2 == null) {
    return switch (l) {
      'te' => '$book $chవ అధ్యాయం, $v1వ వచనం', 'kn' => '$book $chನೇ ಅಧ್ಯಾಯ, $v1ನೇ ವಚನ', 'hi' => '$book अध्याय $ch, पद $v1',
      'ta' => '$book $chஆம் அதிகாரம், $v1ஆம் வசனம்', _ => '$book chapter $ch, verse $v1' };
  }
  return switch (l) {
    'te' => '$book $chవ అధ్యాయం, $v1 నుండి $v2 వచనాలు', 'kn' => '$book $chನೇ ಅಧ್ಯಾಯ, $v1 ರಿಂದ $v2 ವಚನಗಳು', 'hi' => '$book अध्याय $ch, पद $v1 से $v2',
    'ta' => '$book $chஆம் அதிகாரம், $v1 முதல் $v2 வசனங்கள்', _ => '$book chapter $ch, verses $v1 to $v2' };
}
