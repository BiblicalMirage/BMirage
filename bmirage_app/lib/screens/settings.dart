import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/updater.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';
import 'pdfs.dart';


const youtubeUrl = 'https://www.youtube.com/@BMirage';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context); final lang = st.lang!; final d = DC.of(context);
    String two(String k) => S.pair(lang, k);
    return DCPage(
      eyebrow: S.en('settings'), title: S.r(lang, 'settings'), titleEn: S.en('settings'),
      slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
        SectionHead(S.pair(lang, 'language')),
        LayoutBuilder(builder: (context, box) => Wrap(spacing: 10, runSpacing: 10, children: [
          for (final c in S.choices) SizedBox(width: c == 'en' ? box.maxWidth : (box.maxWidth - 10) / 2, child: _Choice(
            selected: c == st.choice, onTap: () => st.setChoice(c),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(S.choiceName(c), style: T.title(context, regional: c != 'en', lang: c == 'en' ? lang : c, size: 19)),
              Text(S.choiceSub(c), style: T.label(context, lang: c == 'en' ? lang : c, size: 12.5, color: d.muted, w: 500)),
            ]),
          )),
        ])),
        SectionHead(two('reading')),
        _Segment<ReadMode>(value: st.readMode, onChanged: st.setRead, options: [
          (ReadMode.regional, Icons.translate_rounded, S.native[lang]!),
          (ReadMode.english, Icons.abc_rounded, 'English'),
          (ReadMode.both, Icons.view_agenda_outlined, '${S.native[lang]} + English'),
        ]),
        SectionHead(two('theme')),
        _Segment<ThemeMode>(value: st.themeMode, onChanged: st.setTheme, options: [
          (ThemeMode.system, Icons.brightness_auto_rounded, S.r(lang, 'system')),
          (ThemeMode.light, Icons.light_mode_rounded, S.r(lang, 'light')),
          (ThemeMode.dark, Icons.dark_mode_rounded, S.r(lang, 'dark')),
        ]),
        SectionHead(two('textSize')),
        GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('A', style: T.label(context, lang: lang, size: 13, color: d.muted)),
            Expanded(child: Slider(value: st.textScale, min: .85, max: 1.4, divisions: 11, activeColor: d.gold, inactiveColor: d.surface2,
                label: '${(st.textScale * 100).round()}%', onChanged: st.setScale)),
            Text('A', style: T.label(context, lang: lang, size: 22, color: d.muted)),
          ]),
          Bi(r: S.r(lang, 'tagline'), en: S.english('tagline'), style: (r) => T.body(context, regional: r, lang: lang, size: 16)),
        ])),
        SectionHead(S.pair(lang, 'more')),
        _LinkCard(icon: Icons.picture_as_pdf_rounded, color: d.gold, title: S.r(lang, 'allPdfs'), sub: S.r(lang, 'allPdfsSub'),
            onTap: () => push(context, const PdfLibrary())),
        const SizedBox(height: 12),
        _LinkCard(icon: Icons.smart_display_rounded, color: d.ruby, title: S.r(lang, 'youtube'), sub: '@BMirage · ${S.r(lang, 'youtubeSub')}',
            onTap: () => openUrl(youtubeUrl)),
        SectionHead(S.en('about')),
        GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('assets/icon.jpg', width: 56, height: 56, fit: BoxFit.cover)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Biblical Mirage', style: T.title(context, regional: false, lang: lang, size: 22)),
              Text('${S.r(lang, 'version')} ${Updater.version}', style: T.label(context, lang: lang, size: 13, color: d.muted, w: 500)),
            ])),
          ]),
          const SizedBox(height: 14),
          _Fact(icon: Icons.wifi_off_rounded, text: S.r(lang, 'offline')),
          _Fact(icon: Icons.lock_open_rounded, text: S.r(lang, 'openSource')),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            if (Updater.supported) GoldButton(text: S.r(lang, 'checkUpdate'), icon: Icons.system_update_rounded, onPressed: () => Updater.checkNow(context)),
            LineButton(text: S.r(lang, 'website'), icon: Icons.public_rounded, onPressed: () => openUrl(siteBase(lang))),
            LineButton(text: 'YouTube', icon: Icons.smart_display_rounded, onPressed: () => openUrl(youtubeUrl)),
          ]),
        ])),
      ]))],
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon; final String text;
  const _Fact({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
      Icon(icon, size: 18, color: d.emerald), const SizedBox(width: 10),
      Expanded(child: Text(text, style: T.body(context, regional: true, lang: lang, size: 14.5))),
    ]));
  }
}

class _Choice extends StatelessWidget {
  final bool selected; final VoidCallback onTap; final Widget child;
  const _Choice({required this.selected, required this.onTap, required this.child});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context);
    return Semantics(selected: selected, button: true, child: Material(
      color: selected ? d.gold.withValues(alpha: .14) : d.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: selected ? d.gold : d.line, width: selected ? 1.6 : 1)),
      child: InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: Row(children: [
        Expanded(child: child),
        if (selected) Icon(Icons.check_circle_rounded, color: d.gold, size: 20),
      ]))),
    ));
  }
}

class _Segment<V> extends StatelessWidget {
  final V value; final ValueChanged<V> onChanged; final List<(V, IconData, String)> options;
  const _Segment({required this.value, required this.onChanged, required this.options});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang!;
    return Row(children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: _Choice(selected: options[i].$1 == value, onTap: () => onChanged(options[i].$1), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(options[i].$2, color: options[i].$1 == value ? d.gold : d.muted),
          const SizedBox(height: 4),
          Text(options[i].$3, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: T.label(context, lang: lang, size: 12.5, w: 600)),
        ]))),
      ],
    ]);
  }
}


class _LinkCard extends StatelessWidget {
  final IconData icon; final Color color; final String title, sub; final VoidCallback onTap;
  const _LinkCard({required this.icon, required this.color, required this.title, required this.sub, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang ?? 'te';
    return GlassCard(tint: color, onTap: onTap, padding: const EdgeInsets.all(16), child: Row(children: [
      Container(width: 46, height: 46, decoration: BoxDecoration(shape: BoxShape.circle, color: d.surface),
          child: Icon(icon, color: color, size: 26)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: T.title(context, regional: hasIndic(title), lang: lang, size: 18)),
        const SizedBox(height: 2),
        Text(sub, style: T.body(context, regional: hasIndic(sub), lang: lang, size: 13.5, color: d.muted)),
      ])),
      Icon(Icons.chevron_right_rounded, color: d.muted),
    ]));
  }
}
