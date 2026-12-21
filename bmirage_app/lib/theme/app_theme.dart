import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import 'tokens.dart';

/// One place for every text style. Text in the regional language uses the script's
/// Noto family; English uses the Desert Cult fonts. Nothing else picks fonts.
class T {
  static TextStyle _s(String family, List<String> fb, double size, double w, Color c, {double h = 1.45, double ls = 0}) =>
      TextStyle(fontFamily: family, fontFamilyFallback: fb, fontSize: size, fontWeight: _fw(w),
          fontVariations: [FontVariation('wght', w)], color: c, height: h, letterSpacing: ls);

  static FontWeight _fw(double w) => FontWeight.values[((w / 100).round() - 1).clamp(0, 8)];

  /// Big display heading (hero, screen titles).
  static TextStyle display(BuildContext c, {required bool regional, required String lang, double size = 34}) {
    final d = DC.of(c);
    regional = regional && S.ui != 'en';
    return regional
        ? _s(Fonts.serifFor(lang), [Fonts.display, ...Fonts.serifFallback(lang)], size * .82, 650, d.ink, h: 1.3)
        : _s(Fonts.display, Fonts.serifFallback(lang), size, 600, d.ink, h: 1.08, ls: .2);
  }

  /// Card / section titles.
  static TextStyle title(BuildContext c, {required bool regional, required String lang, double size = 21, Color? color}) {
    final d = DC.of(c);
    regional = regional && S.ui != 'en';
    return regional
        ? _s(Fonts.serifFor(lang), [Fonts.display, ...Fonts.serifFallback(lang)], size * .86, 620, color ?? d.ink, h: 1.35)
        : _s(Fonts.display, Fonts.serifFallback(lang), size * 1.05, 650, color ?? d.ink, h: 1.15);
  }

  /// Reading text.
  static TextStyle body(BuildContext c, {required bool regional, required String lang, double size = 16, Color? color, double w = 400}) {
    final d = DC.of(c);
    regional = regional && S.ui != 'en';
    return regional
        ? _s(Fonts.sansFor(lang), [Fonts.ui, ...Fonts.sansFallback(lang)], size, w, color ?? d.ink, h: 1.7)
        : _s(Fonts.ui, Fonts.sansFallback(lang), size, w, color ?? d.ink, h: 1.6);
  }

  /// Small UI label (buttons, chips, meta).
  static TextStyle label(BuildContext c, {required String lang, double size = 13.5, Color? color, double w = 560}) =>
      _s(Fonts.ui, [Fonts.sansFor(lang), ...Fonts.sansFallback(lang)], size, w, color ?? DC.of(c).ink, h: 1.3);

  /// Eyebrow: mono, spaced, gold — Latin only (Indic scripts must not be letter-spaced).
  static TextStyle eyebrow(BuildContext c, {required String lang, Color? color}) =>
      _s(Fonts.mono, [Fonts.sansFor(lang)], 11.5, 600, color ?? DC.of(c).gold, h: 1.2, ls: 2.2);
}

ThemeData buildTheme(DC d, String lang) {
  final base = d.dark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
  final scheme = ColorScheme.fromSeed(
    seedColor: DC.goldFill, brightness: d.dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: d.gold, onPrimary: d.dark ? d.onGold : Colors.white, surface: d.surface, onSurface: d.ink,
    surfaceContainerHighest: d.surface2, outline: d.line, secondary: d.amethyst, error: d.ruby,
  );
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: d.bg,
    extensions: [d],
    splashFactory: InkSparkle.splashFactory,
    textTheme: base.textTheme.apply(fontFamily: Fonts.ui, fontFamilyFallback: Fonts.sansFallback(lang), bodyColor: d.ink, displayColor: d.ink),
    dividerTheme: DividerThemeData(color: d.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(backgroundColor: Colors.transparent, foregroundColor: d.ink, elevation: 0, scrolledUnderElevation: 0, centerTitle: false),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: d.surface, modalBackgroundColor: d.surface, showDragHandle: true, dragHandleColor: d.line),
    snackBarTheme: SnackBarThemeData(backgroundColor: d.surface2, contentTextStyle: TextStyle(color: d.ink, fontFamily: Fonts.ui), behavior: SnackBarBehavior.floating),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: d.surface.withValues(alpha: .92), indicatorColor: d.gold.withValues(alpha: .18), elevation: 0, height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(fontFamily: Fonts.ui, fontFamilyFallback: Fonts.sansFallback(lang), fontSize: 11.5,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500, color: s.contains(WidgetState.selected) ? d.ink : d.muted)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? d.gold : d.muted)),
    ),
    chipTheme: ChipThemeData(backgroundColor: d.surface, selectedColor: d.gold.withValues(alpha: .2), side: BorderSide(color: d.line),
        labelStyle: TextStyle(color: d.ink, fontFamily: Fonts.ui, fontFamilyFallback: Fonts.sansFallback(lang)), shape: const StadiumBorder()),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: d.surface, hintStyle: TextStyle(color: d.muted),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: d.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: d.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: d.gold, width: 1.6)),
    ),
  );
}
