import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/prophecy_show.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';
import 'contra.dart';
import 'prophecies.dart';

/// Animated presentation "Was Jesus foretold?": plays slide by slide like a story
/// (progress bars on top, pause, swipe or tap the arrows), each slide animating in.
class ProphecyShowScreen extends StatefulWidget {
  final bool autoPlay;
  const ProphecyShowScreen({super.key, this.autoPlay = true});
  @override
  State<ProphecyShowScreen> createState() => _ProphecyShowScreenState();
}

class _ProphecyShowScreenState extends State<ProphecyShowScreen> with TickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this)..addStatusListener((s) { if (s == AnimationStatus.completed) _next(); });
  late final _loop = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  late bool _playing = widget.autoPlay;
  int _i = 0;
  Future<List<dynamic>>? _data;
  Map<String, Map<String, dynamic>> _items = const {};

  static const _slides = ProphecyShow.slides;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_data == null) {
      final lang = AppScope.of(context).lang!;
      _data = Future.wait([Repo.contra(lang), Repo.verses(lang)]).then((r) {
        _items = {for (final i in List<Map<String, dynamic>>.from((r[0] as Map)['items'])) i['id'] as String: i};
        if (mounted) _go(0);
        return r;
      });
    }
  }

  @override
  void dispose() { _clock.dispose(); _loop.dispose(); super.dispose(); }

  String _t(Tx? m, String lang) => m == null ? '' : (S.ui == 'en' ? m['en']! : (m[lang] ?? m['en']!));

  /// Reading time: longer text stays longer on screen.
  Duration _dur(ShowSlide s, String lang) {
    var n = _t(s.h, lang).length + _t(s.b, lang).length;
    final it = _items[s.item];
    if (it != null) {
      n += '${pick(it['title_te'], it['title_en'])}${pick(it['q_te'], it['q_en'])}'.length;
      for (final sd in (it['sides'] as List)) { n += pick(sd['te'], sd['en']).length; }
    }
    n += s.refs.length * 60;
    if (s.kind == 'score') return const Duration(seconds: 12);
    return Duration(milliseconds: (6500 + n * 55).clamp(8000, 30000));
  }

  void _go(int i) {
    final lang = AppScope.of(context).lang!;
    setState(() => _i = i.clamp(0, _slides.length - 1));
    _clock.duration = _dur(_slides[_i], lang);
    if (_playing && _slides[_i].kind != 'end') { _clock.forward(from: 0); } else { _clock.value = 0; }
  }

  void _next() { if (_i < _slides.length - 1) { _go(_i + 1); } else { setState(() => _playing = false); } }
  void _prev() => _go(_i - 1);
  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) { if (_i == _slides.length - 1) { _go(0); } else { _clock.forward(); } } else { _clock.stop(); }
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarField(child: SafeArea(child: FutureBuilder<List<dynamic>>(future: _data, builder: (c, snap) {
        if (!snap.hasData) return Center(child: CircularProgressIndicator(color: d.gold));
        final verses = snap.data![1] as Map<String, dynamic>;
        final s = _slides[_i];
        return Column(children: [
          // story progress
          Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: AnimatedBuilder(animation: _clock, builder: (c, _) => Row(children: [
            for (var k = 0; k < _slides.length; k++) Expanded(child: Container(
              height: 3, margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: d.line),
              child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: k < _i ? 1 : (k == _i ? _clock.value : 0),
                  child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: d.gold))),
            )),
          ]))),
          Padding(padding: const EdgeInsets.fromLTRB(4, 2, 8, 0), child: Row(children: [
            IconButton(tooltip: MaterialLocalizations.of(c).closeButtonTooltip, icon: Icon(Icons.close_rounded, color: d.ink), onPressed: () => Navigator.of(c).maybePop()),
            const StarMark(size: 26), const SizedBox(width: 8),
            Expanded(child: Text(S.r(lang, 'research'), maxLines: 1, overflow: TextOverflow.ellipsis, style: T.label(c, lang: lang, size: 14, color: d.gold, w: 700))),
            Text('${_i + 1} / ${_slides.length}', style: T.label(c, lang: lang, size: 13, color: d.muted, w: 600)),
          ])),
          Expanded(child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (e) { final v = e.primaryVelocity ?? 0; if (v < -250) { _next(); } else if (v > 250) { _prev(); } },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 550), switchInCurve: Curves.easeOutCubic, switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (w, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(a), child: w)),
              child: KeyedSubtree(key: ValueKey(_i), child: _slide(c, s, lang, verses)),
            ),
          )),
          // controls
          Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 12), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton.outlined(tooltip: '‹', onPressed: _i > 0 ? _prev : null,
                style: IconButton.styleFrom(side: BorderSide(color: d.line), minimumSize: const Size(52, 52)), icon: Icon(Icons.skip_previous_rounded, color: d.ink)),
            const SizedBox(width: 18),
            IconButton.filled(tooltip: _playing ? 'Pause' : 'Play', onPressed: _toggle,
                style: IconButton.styleFrom(backgroundColor: DC.goldFill, minimumSize: const Size(64, 64)),
                icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: d.onGold, size: 34)),
            const SizedBox(width: 18),
            IconButton.outlined(tooltip: '›', onPressed: _i < _slides.length - 1 ? _next : null,
                style: IconButton.styleFrom(side: BorderSide(color: d.line), minimumSize: const Size(52, 52)), icon: Icon(Icons.skip_next_rounded, color: d.ink)),
          ])),
        ]);
      }))),
    );
  }

  Widget _slide(BuildContext c, ShowSlide s, String lang, Map<String, dynamic> verses) {
    final d = DC.of(c);
    Widget head(double v, {double size = 28, Color? color}) => _rise(v, Bi(r: s.h?[lang], en: s.h?['en'],
        style: (r) => T.display(c, regional: r, lang: lang, size: size).copyWith(color: color)));
    Widget body(double v, {double size = 16.5}) => _rise(v, Bi(r: s.b?[lang], en: s.b?['en'], gap: 8,
        style: (r) => T.body(c, regional: r, lang: lang, size: size, color: d.ink)));
    Widget scroll(List<Widget> kids) => SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: kids));
    Widget verseList(double t, double from) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var k = 0; k < s.refs.length; k++) Padding(padding: const EdgeInsets.only(top: 12), child: _rise(_seg(t, from + k * .1, from + .3 + k * .1),
          verses[s.refs[k]] != null
              ? VerseBlock(label: s.refs[k], r: '${verses[s.refs[k]]['te'] ?? ''}'.trim().isNotEmpty ? verses[s.refs[k]]['te'] : verses[s.refs[k]]['m'], en: verses[s.refs[k]]['en'])
              : RefChip(s.refs[k]))),
    ]);

    switch (s.kind) {
      case 'title':
        return _Enter(dur: 2600, builder: (c, t) => scroll([
          const SizedBox(height: 10),
          Center(child: SizedBox(width: 220, height: 220, child: AnimatedBuilder(animation: _loop, builder: (c, _) =>
              CustomPaint(painter: _HaloPainter(t: t, loop: _loop.value, gold: d.gold, glow: d.emerald, ink: d.ink))))),
          const SizedBox(height: 18),
          head(_seg(t, .3, .7), size: 34),
          const SizedBox(height: 12),
          body(_seg(t, .5, .9), size: 17),
        ]));
      case 'quote':
        return _Enter(dur: 2400, builder: (c, t) => scroll([
          head(_seg(t, 0, .35)), const SizedBox(height: 12), body(_seg(t, .15, .5)), verseList(t, .35),
        ]));
      case 'kings':
        return _Enter(dur: 5200, builder: (c, t) => scroll([
          head(_seg(t, 0, .2)), const SizedBox(height: 10),
          AspectRatio(aspectRatio: 1.35, child: CustomPaint(painter: _KingsPainter(
            t: t, d: d,
            labels: [for (final k in ['israel', 'syria', 'jeru', 'assyria']) _t(ProphecyShow.labels[k], lang)],
            style: T.label(c, lang: lang, size: 12.5, color: d.ink, w: 650),
          ))),
          const SizedBox(height: 8), body(_seg(t, .1, .35)), verseList(t, .4),
        ]));
      case 'word':
        return _Enter(dur: 4200, builder: (c, t) => scroll([
          head(_seg(t, 0, .2)), const SizedBox(height: 14),
          _rise(_seg(t, .1, .3), _WordBox(top: _t(ProphecyShow.labels['isaiahWrote'], lang), word: 'almah', latin: 'Hebrew', meaning: _t(ProphecyShow.labels['youngWoman'], lang), color: d.emerald)),
          _arrow(_seg(t, .3, .4), d.gold),
          _rise(_seg(t, .35, .55), _WordBox(top: _t(ProphecyShow.labels['greek'], lang), word: 'parthenos', latin: 'Greek · παρθένος', meaning: _t(ProphecyShow.labels['virgin'], lang), color: d.amber)),
          _arrow(_seg(t, .55, .65), d.gold),
          _rise(_seg(t, .6, .78), _WordBox(top: 'Matthew 1:23', word: '“${_t(ProphecyShow.labels['virgin'], lang)}”', latin: '', meaning: '', color: d.ruby)),
          const SizedBox(height: 14),
          _rise(_seg(t, .78, .95), _WordBox(top: _t(ProphecyShow.labels['notUsed'], lang), word: 'betulah', latin: 'Hebrew', meaning: _t(ProphecyShow.labels['virgin'], lang), color: d.muted, struck: true)),
          const SizedBox(height: 16), body(_seg(t, .85, 1)),
        ]));
      case 'timeline':
        return _Enter(dur: 5000, builder: (c, t) => scroll([
          head(_seg(t, 0, .2)), const SizedBox(height: 10),
          AspectRatio(aspectRatio: 1.5, child: CustomPaint(painter: _TimelinePainter(
            t: t, d: d,
            labels: [for (final k in ['tAhaz', 'tDone', 'tJesus']) _t(ProphecyShow.labels[k], lang)], years: _t(ProphecyShow.labels['years'], lang),
            style: T.label(c, lang: lang, size: 12, color: d.ink, w: 650), big: T.display(c, regional: false, lang: lang, size: 40).copyWith(color: d.ruby),
          ))),
          const SizedBox(height: 8), body(_seg(t, .6, .9)),
        ]));
      case 'stamp':
        return _Enter(dur: 3000, builder: (c, t) {
          final st = Curves.elasticOut.transform(_seg(t, .2, .75, curve: Curves.linear));
          return scroll([
            head(_seg(t, 0, .2)), const SizedBox(height: 30),
            Center(child: Opacity(opacity: _seg(t, .2, .3), child: Transform.rotate(angle: -.14, child: Transform.scale(scale: 2.4 - 1.4 * st, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: d.ruby, width: 4)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: d.ruby, width: 1.5)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.close_rounded, color: d.ruby, size: 34), const SizedBox(width: 6),
                  Flexible(child: Text(_t(s.stamp, lang), textAlign: TextAlign.center,
                      style: T.display(c, regional: S.ui != 'en', lang: lang, size: 28).copyWith(color: d.ruby, fontWeight: FontWeight.w800))),
                ]),
              ),
            ))))),
            const SizedBox(height: 34), body(_seg(t, .6, .95), size: 17.5),
            const SizedBox(height: 14),
            _rise(_seg(t, .8, 1), Wrap(spacing: 8, runSpacing: 8, children: [for (final r in ['Isaiah 7:14', 'Isaiah 7:16', 'Isaiah 8:3-4']) RefChip(r)])),
          ]);
        });
      case 'chapter':
        return _Enter(dur: 2600, builder: (c, t) => scroll([
          const SizedBox(height: 40),
          Center(child: Transform.scale(scale: .6 + .4 * _seg(t, 0, .4, curve: Curves.easeOutBack), child: Opacity(opacity: _seg(t, 0, .3), child: Container(
            width: 110, height: 110,
            decoration: BoxDecoration(shape: BoxShape.circle, color: d.sapphire.withValues(alpha: .15), border: Border.all(color: d.sapphire, width: 2),
                boxShadow: [BoxShadow(color: d.sapphire.withValues(alpha: .4), blurRadius: 30)]),
            child: Icon(Icons.travel_explore_rounded, size: 54, color: d.sapphire))))),
          const SizedBox(height: 30),
          head(_seg(t, .25, .6), size: 32),
          const SizedBox(height: 10),
          _rise(_seg(t, .4, .7), Container(height: 3, width: 120 * _seg(t, .4, .8), color: d.gold)),
          const SizedBox(height: 16),
          body(_seg(t, .5, .9), size: 17),
        ]));
      case 'item':
        final it = _items[s.item];
        if (it == null) return const SizedBox();
        final sides = List<Map<String, dynamic>>.from(it['sides']);
        final kc = Kinds.color(c, it['k'] as String);
        final no = ProphecyShow.checked.indexOf(s.item!);
        return _Enter(dur: 3200, builder: (c, t) => scroll([
          _rise(_seg(t, 0, .2), Row(children: [
            Expanded(child: Align(alignment: Alignment.centerLeft, child: Badge2(Kinds.label(lang, it['k'] as String), color: kc, icon: Kinds.icons[it['k']]))),
            const SizedBox(width: 10),
            if (no >= 0) Text('#${no + 1}', style: T.label(c, lang: lang, size: 14, color: d.gold, w: 800)),
          ])),
          const SizedBox(height: 12),
          _rise(_seg(t, .05, .3), Bi(r: it['title_te'], en: it['title_en'], style: (r) => T.display(c, regional: r, lang: lang, size: 26))),
          const SizedBox(height: 14),
          for (var k = 0; k < sides.length; k++) ...[
            if (k > 0) _rise(_seg(t, .35 + k * .12, .5 + k * .12), Padding(padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [Icon(Icons.south_rounded, color: d.ruby, size: 20), const SizedBox(width: 6),
                  Expanded(child: Divider(color: d.ruby.withValues(alpha: .4)))]))),
            _slideX(_seg(t, .2 + k * .2, .45 + k * .2), k.isEven ? -1 : 1, _MiniSide(side: sides[k], verses: verses,
                color: k == 0 ? d.gold : d.ruby, label: S.r(lang, k == 0 ? 'claim' : 'inContext'), icon: k == 0 ? Icons.record_voice_over_rounded : Icons.close_rounded)),
          ],
          const SizedBox(height: 14),
          if ('${it['q_te']}${it['q_en']}'.trim().isNotEmpty) _rise(_seg(t, .75, 1), GlassCard(tint: kc, padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.help_rounded, color: kc), const SizedBox(width: 10),
            Expanded(child: Bi(r: it['q_te'], en: it['q_en'], gap: 8, style: (r) => T.title(c, regional: r, lang: lang, size: 17))),
          ]))),
          const SizedBox(height: 10),
          _rise(_seg(t, .85, 1), Align(alignment: Alignment.centerRight, child: TextButton.icon(
            onPressed: () { if (_playing) _toggle(); push(c, ContraDetail(item: it)); },
            icon: Icon(Icons.menu_book_rounded, size: 16, color: d.gold),
            label: Text(S.r(lang, 'readVerses'), style: T.label(c, lang: lang, size: 13.5, color: d.gold, w: 650))))),
        ]));
      case 'score':
        final ids = ProphecyShow.checked;
        return _Enter(dur: 5200, builder: (c, t) => scroll([
          head(_seg(t, 0, .15)), const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _Counter(value: (ids.length * _seg(t, .05, .35)).round(), label: S.r(lang, 'checked'), color: d.sapphire)),
            const SizedBox(width: 12),
            Expanded(child: _Counter(value: 0, label: S.r(lang, 'fulfilledClaim'), color: d.ruby, pulse: _seg(t, .35, .5))),
          ]),
          const SizedBox(height: 18),
          for (var k = 0; k < ids.length; k++)
            if (_items[ids[k]] != null) _rise(_seg(t, .3 + k * .055, .4 + k * .055), Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 26, height: 26, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: d.ruby.withValues(alpha: .16), border: Border.all(color: d.ruby)),
                  child: Icon(Icons.close_rounded, size: 16, color: d.ruby)),
              const SizedBox(width: 10),
              Expanded(child: Text(pick(_items[ids[k]]!['title_te'], _items[ids[k]]!['title_en']), style: T.body(c, regional: S.ui != 'en', lang: lang, size: 14.5, color: d.ink))),
            ]))),
        ]));
      case 'end':
      default:
        return _Enter(dur: 2400, builder: (c, t) => scroll([
          const SizedBox(height: 24),
          Center(child: _rise(_seg(t, 0, .3), Icon(Icons.menu_book_rounded, size: 64, color: d.gold))),
          const SizedBox(height: 22),
          head(_seg(t, .15, .45), size: 30),
          const SizedBox(height: 12),
          body(_seg(t, .3, .6), size: 17),
          const SizedBox(height: 26),
          _rise(_seg(t, .5, .8), Wrap(spacing: 12, runSpacing: 12, children: [
            GoldButton(text: S.r(lang, 'replay'), icon: Icons.replay_rounded, onPressed: () { setState(() => _playing = true); _go(0); }),
            LineButton(text: S.r(lang, 'failedProph'), icon: Icons.visibility_outlined,
                onPressed: () => Navigator.of(c).pushReplacement(MaterialPageRoute(builder: (_) => const FailedProphecies()))),
          ])),
        ]));
    }
  }
}

// ───────────────────────── animation helpers ─────────────────────────

double _seg(double t, double a, double b, {Curve curve = Curves.easeOutCubic}) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

Widget _rise(double v, Widget w) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 22 * (1 - v)), child: w));
Widget _slideX(double v, int dir, Widget w) => Opacity(opacity: v, child: Transform.translate(offset: Offset(dir * 46 * (1 - v), 0), child: w));
Widget _arrow(double v, Color c) => Opacity(opacity: v, child: Padding(padding: const EdgeInsets.symmetric(vertical: 4),
    child: Center(child: Transform.translate(offset: Offset(0, -8 * (1 - v)), child: Icon(Icons.arrow_downward_rounded, color: c, size: 26)))));

/// Runs a one-shot entrance animation when a slide appears.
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

// ───────────────────────── pieces ─────────────────────────

class _WordBox extends StatelessWidget {
  final String top, word, latin, meaning; final Color color; final bool struck;
  const _WordBox({required this.top, required this.word, required this.latin, required this.meaning, required this.color, this.struck = false});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Opacity(opacity: struck ? .75 : 1, child: GlassCard(tint: color, padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(top, style: T.label(context, lang: lang, size: 12.5, color: color, w: 700)),
        const SizedBox(height: 4),
        Text(word, style: T.display(context, regional: hasIndic(word), lang: lang, size: 30).copyWith(
            color: d.ink, decoration: struck ? TextDecoration.lineThrough : null, decorationColor: d.ruby, decorationThickness: 2.5)),
      ])),
      if (latin.isNotEmpty || meaning.isNotEmpty) Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        if (latin.isNotEmpty) Text(latin, style: T.body(context, regional: false, lang: lang, size: 15, color: d.muted).copyWith(fontStyle: FontStyle.italic)),
        if (meaning.isNotEmpty) Text('= $meaning', style: T.label(context, lang: lang, size: 15, color: color, w: 700)),
      ]),
    ])));
  }
}

class _MiniSide extends StatelessWidget {
  final Map<String, dynamic> side, verses; final Color color; final String label; final IconData icon;
  const _MiniSide({required this.side, required this.verses, required this.color, required this.label, required this.icon});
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

class _Counter extends StatelessWidget {
  final int value; final String label; final Color color; final double pulse;
  const _Counter({required this.value, required this.label, required this.color, this.pulse = 0});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: color.withValues(alpha: .12), border: Border.all(color: color.withValues(alpha: .6)),
          boxShadow: [BoxShadow(color: color.withValues(alpha: .45 * math.sin(pulse * math.pi)), blurRadius: 26)]),
      child: Column(children: [
        Text('$value', style: T.display(context, regional: false, lang: lang, size: 52).copyWith(color: color, height: 1)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: T.label(context, lang: lang, size: 13, color: d.ink, w: 650)),
      ]),
    );
  }
}

// ───────────────────────── painters ─────────────────────────

/// Title art: a glowing star with turning rings and a question mark.
class _HaloPainter extends CustomPainter {
  final double t, loop; final Color gold, glow, ink;
  _HaloPainter({required this.t, required this.loop, required this.gold, required this.glow, required this.ink});
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero); final r = s.shortestSide / 2;
    final e = Curves.easeOutBack.transform(t.clamp(0, 1));
    c.drawCircle(o, r * .95 * e, Paint()..shader = RadialGradient(colors: [glow.withValues(alpha: .35), glow.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: o, radius: r)));
    // rays
    final ray = Paint()..strokeCap = StrokeCap.round;
    for (var k = 0; k < 12; k++) {
      final a = k * math.pi / 6 + loop * math.pi * 2 / 6;
      final len = r * (.55 + .12 * math.sin(loop * math.pi * 2 * 2 + k)) * e;
      ray..color = gold.withValues(alpha: .35 + .25 * (k.isEven ? 1 : 0))..strokeWidth = k.isEven ? 2.4 : 1.2;
      c.drawLine(o + Offset(math.cos(a), math.sin(a)) * r * .38, o + Offset(math.cos(a), math.sin(a)) * len, ray);
    }
    // turning dashed rings
    for (var ring = 0; ring < 2; ring++) {
      final rr = r * (ring == 0 ? .78 : .9) * e;
      final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = gold.withValues(alpha: ring == 0 ? .6 : .3);
      final dir = ring == 0 ? 1 : -1;
      for (var k = 0; k < 24; k++) {
        final a0 = k * math.pi / 12 + dir * loop * math.pi * 2;
        c.drawArc(Rect.fromCircle(center: o, radius: rr), a0, math.pi / 24, false, p);
      }
      final ma = dir * loop * math.pi * 2 * (ring == 0 ? 1 : .7);
      c.drawCircle(o + Offset(math.cos(ma), math.sin(ma)) * rr, 4, Paint()..color = ring == 0 ? gold : glow);
    }
    // core star
    final core = Path();
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4 - math.pi / 2;
      final rad = (k.isEven ? r * .36 : r * .14) * e;
      final pt = o + Offset(math.cos(a), math.sin(a)) * rad;
      k == 0 ? core.moveTo(pt.dx, pt.dy) : core.lineTo(pt.dx, pt.dy);
    }
    core.close();
    c.drawPath(core, Paint()..color = gold.withValues(alpha: .25)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    c.drawPath(core, Paint()..shader = RadialGradient(colors: [Colors.white, gold]).createShader(Rect.fromCircle(center: o, radius: r * .36)));
    final tp = TextPainter(text: TextSpan(text: '?', style: TextStyle(fontSize: r * .34 * e + 1, fontWeight: FontWeight.w800, color: const Color(0xFF1A1205))), textDirection: TextDirection.ltr)..layout();
    tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
  }
  @override
  bool shouldRepaint(_HaloPainter o) => o.t != t || o.loop != loop;
}

/// Isaiah 7: Israel and Syria march on Jerusalem; then Assyria sweeps both away.
class _KingsPainter extends CustomPainter {
  final double t; final DC d; final List<String> labels; final TextStyle style;
  _KingsPainter({required this.t, required this.d, required this.labels, required this.style});

  void _label(Canvas c, String s, Offset at, {Color? color, bool above = false}) {
    final tp = TextPainter(text: TextSpan(text: s, style: style.copyWith(color: color ?? style.color)), textDirection: TextDirection.ltr, textAlign: TextAlign.center)
      ..layout(maxWidth: 150);
    tp.paint(c, Offset(at.dx - tp.width / 2, above ? at.dy - tp.height - 18 : at.dy + 18));
  }

  void _arrowLine(Canvas c, Offset a, Offset b, double p, Color col, double w) {
    if (p <= 0) return;
    final end = Offset.lerp(a, b, p)!;
    final paint = Paint()..color = col..strokeWidth = w..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    c.drawLine(a, end, paint);
    final dir = (b - a) / (b - a).distance;
    final n = Offset(-dir.dy, dir.dx);
    final head = Path()..moveTo(end.dx, end.dy)..lineTo((end - dir * 14 + n * 8).dx, (end - dir * 14 + n * 8).dy)
      ..lineTo((end - dir * 14 - n * 8).dx, (end - dir * 14 - n * 8).dy)..close();
    c.drawPath(head, Paint()..color = col);
  }

  void _cross(Canvas c, Offset o, double p) {
    if (p <= 0) return;
    final r = 16 * p;
    final paint = Paint()..color = d.ruby..strokeWidth = 4..strokeCap = StrokeCap.round;
    c.drawLine(o + Offset(-r, -r), o + Offset(r, r), paint);
    c.drawLine(o + Offset(r, -r), o + Offset(-r, r), paint);
  }

  @override
  void paint(Canvas c, Size s) {
    final israel = Offset(s.width * .24, s.height * .26), syria = Offset(s.width * .7, s.height * .26), jeru = Offset(s.width * .5, s.height * .74);
    final appear = _seg(t, 0, .15);
    // land
    final land = Paint()..color = d.gold.withValues(alpha: .06 * appear);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, s.width, s.height), const Radius.circular(18)), land);
    // Jerusalem: walls and towers
    final jp = Paint()..color = d.gold.withValues(alpha: appear);
    c.drawCircle(jeru, 34, Paint()..color = d.gold.withValues(alpha: .18 * appear)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    final wall = Rect.fromCenter(center: jeru, width: 52, height: 22);
    c.drawRect(wall, jp);
    for (var k = 0; k < 4; k++) { c.drawRect(Rect.fromLTWH(wall.left + k * 14, wall.top - 8, 8, 8), jp); }
    _label(c, labels[2], jeru, color: d.gold.withValues(alpha: appear));
    // two kings
    for (final (o, name) in [(israel, labels[0]), (syria, labels[1])]) {
      c.drawCircle(o, 15 * appear, Paint()..color = d.ruby.withValues(alpha: .3));
      c.drawCircle(o, 15 * appear, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = d.ruby);
      _label(c, name, o, color: style.color!.withValues(alpha: appear), above: true);
    }
    final march = _seg(t, .15, .45);
    _arrowLine(c, israel + const Offset(10, 14), jeru + const Offset(-22, -24), march, d.ruby, 3.5);
    _arrowLine(c, syria + const Offset(-10, 14), jeru + const Offset(22, -24), march, d.ruby, 3.5);
    // Assyria sweeps in from the north-east
    final sw = _seg(t, .55, .8);
    if (sw > 0) {
      final from = Offset(s.width - 6, s.height * .55);
      final glow = Paint()..color = d.amber.withValues(alpha: .25 * sw)..strokeWidth = 18..strokeCap = StrokeCap.round;
      c.drawLine(from, Offset.lerp(from, syria, sw)!, glow);
      _arrowLine(c, from, syria + const Offset(14, 10), sw, d.amber, 5);
      final sw2 = _seg(t, .7, .9);
      _arrowLine(c, syria, israel + const Offset(14, -4), sw2, d.amber, 4);
      final lt = TextPainter(text: TextSpan(text: labels[3], style: style.copyWith(color: d.amber, fontWeight: FontWeight.w800)), textDirection: TextDirection.ltr)..layout();
      lt.paint(c, Offset(s.width - lt.width - 8, s.height * .55 + 10));
    }
    _cross(c, syria, _seg(t, .78, .88, curve: Curves.easeOutBack));
    _cross(c, israel, _seg(t, .88, 1, curve: Curves.easeOutBack));
  }
  @override
  bool shouldRepaint(_KingsPainter o) => o.t != t;
}

/// 735 BCE sign → 732 BCE fulfilled → ~5 BCE Jesus: the gap counts up.
class _TimelinePainter extends CustomPainter {
  final double t; final DC d; final List<String> labels; final String years; final TextStyle style, big;
  _TimelinePainter({required this.t, required this.d, required this.labels, required this.years, required this.style, required this.big});

  @override
  void paint(Canvas c, Size s) {
    final x0 = 16.0, x1 = s.width - 16, y = s.height * .62;
    double x(int bce) => x0 + (745 - bce) / 745 * (x1 - x0);
    final draw = _seg(t, 0, .3);
    final axis = Paint()..color = d.muted..strokeWidth = 2;
    c.drawLine(Offset(x0, y), Offset(x0 + (x1 - x0) * draw, y), axis);
    // century ticks
    for (var b = 700; b > 0; b -= 100) {
      if (x(b) > x0 + (x1 - x0) * draw) break;
      c.drawLine(Offset(x(b), y - 4), Offset(x(b), y + 4), axis);
    }
    void marker(int bce, Color col, String label, double p, {required bool above, required bool right, double extra = 0}) {
      if (p <= 0) return;
      final o = Offset(x(bce), y);
      c.drawCircle(o, 12 * p, Paint()..color = col.withValues(alpha: .25));
      c.drawCircle(o, 6 * p, Paint()..color = col);
      final tp = TextPainter(text: TextSpan(text: label, style: style.copyWith(color: col)), textDirection: TextDirection.ltr, textAlign: right ? TextAlign.right : TextAlign.left)
        ..layout(maxWidth: s.width * .55);
      final dy = above ? -tp.height - 18 : 18.0 + extra;
      c.drawLine(o, o + Offset(0, above ? -14 : 14 + extra), Paint()..color = col.withValues(alpha: p)..strokeWidth = 1.5);
      tp.paint(c, Offset(right ? o.dx - tp.width + 6 : o.dx - 6, o.dy + dy));
    }
    marker(735, d.gold, labels[0], _seg(t, .2, .32, curve: Curves.easeOutBack), above: true, right: false);
    marker(732, d.emerald, labels[1], _seg(t, .3, .42, curve: Curves.easeOutBack), above: false, right: false);
    // the gap
    final g = _seg(t, .42, .85, curve: Curves.easeInOutCubic);
    if (g > 0) {
      final a = x(735), b = a + (x(5) - a) * g;
      final by = y - s.height * .3;
      final br = Paint()..color = d.ruby..strokeWidth = 2.5..style = PaintingStyle.stroke;
      c.drawPath(Path()..moveTo(a, by + 10)..lineTo(a, by)..lineTo(b, by)..lineTo(b, by + 10), br);
      c.drawRect(Rect.fromLTRB(a, y - 3, b, y + 3), Paint()..color = d.ruby.withValues(alpha: .35));
      final n = (730 * g).round();
      final tp = TextPainter(text: TextSpan(children: [TextSpan(text: '$n ', style: big), TextSpan(text: years, style: style.copyWith(color: d.ruby, fontSize: 15))]),
          textDirection: TextDirection.ltr)..layout();
      tp.paint(c, Offset(((a + b) / 2 - tp.width / 2).clamp(0, s.width - tp.width), by - tp.height - 4));
    }
    marker(5, d.ruby, labels[2], _seg(t, .82, .95, curve: Curves.easeOutBack), above: false, right: true, extra: style.fontSize! * 2.4);
  }
  @override
  bool shouldRepaint(_TimelinePainter o) => o.t != t;
}
