import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';

/// First launch: the art, the name, and four language cards.
class Onboarding extends StatefulWidget {
  const Onboarding({super.key});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  String _pick = 'te';
  String get _fl => _pick == 'en' ? 'te' : _pick; // font / data language

  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    return Scaffold(
      body: StarField(
        child: SafeArea(
          child: LayoutBuilder(builder: (c, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 46),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SizedBox(height: 8),
                Center(child: Container(
                  width: 148, height: 148,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(34), border: Border.all(color: d.gold.withValues(alpha: .55), width: 1.4),
                      boxShadow: [BoxShadow(color: d.gold.withValues(alpha: .25), blurRadius: 40)]),
                  child: ClipRRect(borderRadius: BorderRadius.circular(33), child: Image.asset('assets/icon.jpg', fit: BoxFit.cover)),
                )),
                const SizedBox(height: 26),
                Center(child: Eyebrow(S.english('tagline'))),
                const SizedBox(height: 10),
                Text.rich(TextSpan(children: [
                  TextSpan(text: 'Biblical ', style: T.display(context, regional: false, lang: _fl, size: 44)),
                  TextSpan(text: 'Mirage', style: T.display(context, regional: false, lang: _fl, size: 44).copyWith(color: d.gold)),
                ]), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                if (_pick != 'en') Text(S.r(_pick, 'tagline'), textAlign: TextAlign.center, style: T.body(context, regional: true, lang: _fl, size: 16, color: d.muted)),
                const SizedBox(height: 30),
                Text(S.r(_pick, 'chooseLang'), style: T.title(context, regional: _pick != 'en', lang: _fl, size: 20)),
                if (_pick != 'en') Text(S.english('chooseLang'), style: T.label(context, lang: _fl, color: d.muted, w: 450)),
                const SizedBox(height: 14),
                LayoutBuilder(builder: (c, box) => Wrap(spacing: 12, runSpacing: 12, children: [
                  for (final l in S.choices) SizedBox(width: l == 'en' ? box.maxWidth : (box.maxWidth - 12) / 2,
                      child: _LangCard(lang: l, selected: _pick == l, onTap: () => setState(() => _pick = l))),
                ])),
                const SizedBox(height: 26),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: DC.goldFill, foregroundColor: d.onGold, minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                  onPressed: () => AppScope.read(context).setChoice(_pick),
                  child: Text(_pick == 'en' ? S.english('start') : '${S.r(_pick, 'start')}  ·  ${S.english('start')}', style: T.label(context, lang: _fl, size: 16, color: d.onGold, w: 700)),
                ),
                const SizedBox(height: 14),
                Text('${S.english('offline')} · ${S.english('openSource')}', textAlign: TextAlign.center, style: T.label(context, lang: _fl, size: 12.5, color: d.muted, w: 450)),
              ]),
            ),
          )),
        ),
      ),
    );
  }
}

class _LangCard extends StatelessWidget {
  final String lang; final bool selected; final VoidCallback onTap;
  const _LangCard({required this.lang, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    final fl = lang == 'en' ? 'te' : lang;
    return Semantics(selected: selected, button: true, label: S.choiceName(lang), child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: selected ? [BoxShadow(color: d.gold.withValues(alpha: .28), blurRadius: 18)] : const []),
      child: GlassCard(
        onTap: onTap, tint: selected ? d.gold : null, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(S.choiceName(lang), style: lang == 'en'
                ? T.title(context, regional: false, lang: fl, size: 24, color: selected ? d.gold : d.ink)
                : T.title(context, regional: true, lang: fl, size: 24, color: selected ? d.gold : d.ink)),
            Text(S.choiceSub(lang), style: T.label(context, lang: fl, color: d.muted, w: 500)),
          ])),
          if (selected) Icon(Icons.check_circle_rounded, color: d.gold, size: 22),
        ]),
      ),
    ));
  }
}
