import 'package:flutter/material.dart';

/// Desert Cult design tokens. Every text/background pair here is checked for
/// WCAG AA contrast (>= 4.5:1) in test/contrast_test.dart.
@immutable
class DC extends ThemeExtension<DC> {
  final Color bg, surface, surface2, ink, muted, line, gold, goldStrong, onGold;
  final Color emerald, ruby, sapphire, amethyst, amber, teal;
  final Color glowA, glowB, glowC, starLine, dust;
  final bool dark;

  const DC({
    required this.bg, required this.surface, required this.surface2, required this.ink,
    required this.muted, required this.line, required this.gold, required this.goldStrong,
    required this.onGold, required this.emerald, required this.ruby, required this.sapphire,
    required this.amethyst, required this.amber, required this.teal, required this.glowA,
    required this.glowB, required this.glowC, required this.starLine, required this.dust,
    required this.dark,
  });

  /// Night: the Desert Cult palette.
  static const night = DC(
    bg: Color(0xFF070B16), surface: Color(0xFF0E1528), surface2: Color(0xFF16203A),
    ink: Color(0xFFEFE8D8), muted: Color(0xFFB3AEC2), line: Color(0x38D9B45A),
    gold: Color(0xFFD9B45A), goldStrong: Color(0xFFF4DC94), onGold: Color(0xFF1A1205),
    emerald: Color(0xFF34C38F), ruby: Color(0xFFF07A86), sapphire: Color(0xFF7FA6F2),
    amethyst: Color(0xFFB794F6), amber: Color(0xFFF2A33A), teal: Color(0xFF2EC4C4),
    glowA: Color(0x295B8DEF), glowB: Color(0x24D9B45A), glowC: Color(0x1AA77BF3),
    starLine: Color(0x17D9B45A), dust: Color(0xFFF4DC94), dark: true,
  );

  /// Day: the same design on ivory parchment, colours deepened for contrast.
  static const day = DC(
    bg: Color(0xFFF7F1E3), surface: Color(0xFFFFFBF2), surface2: Color(0xFFEFE5CF),
    ink: Color(0xFF1B1A2B), muted: Color(0xFF585267), line: Color(0x47A0731E),
    gold: Color(0xFF7A5A10), goldStrong: Color(0xFF5E4408), onGold: Color(0xFF1A1205),
    emerald: Color(0xFF0B6E4A), ruby: Color(0xFFB0263A), sapphire: Color(0xFF2552B5),
    amethyst: Color(0xFF6A3FC0), amber: Color(0xFF8F4E00), teal: Color(0xFF0B6B6B),
    glowA: Color(0x1A5B8DEF), glowB: Color(0x38D9B45A), glowC: Color(0x14A77BF3),
    starLine: Color(0x1FA0731E), dust: Color(0xFFAA781E), dark: false,
  );

  /// Bright gold used for filled buttons in both themes (onGold text on it).
  static const goldFill = Color(0xFFD9B45A);

  List<Color> get jewels => [amethyst, ruby, sapphire, amber, emerald, teal];

  static DC of(BuildContext c) => Theme.of(c).extension<DC>()!;

  @override
  DC copyWith() => this;

  @override
  DC lerp(ThemeExtension<DC>? other, double t) => t < .5 ? this : (other as DC? ?? this);
}

/// Font families per script. Latin uses the Desert Cult pairing (Cormorant + Inter);
/// Indic scripts use Noto Serif for headings and Noto Sans for reading text.
class Fonts {
  static const display = 'Cormorant';
  static const ui = 'Inter';
  static const mono = 'JetMono';
  /// Emoji face (the phone's own on Android; named so screenshots can load the same one).
  static const emoji = ['Noto Color Emoji', 'Apple Color Emoji'];

  static const _sans = {'te': 'NotoSansTelugu', 'kn': 'NotoSansKannada', 'hi': 'NotoSansDevanagari', 'ta': 'NotoSansTamil'};
  static const _serif = {'te': 'NotoSerifTelugu', 'kn': 'NotoSerifKannada', 'hi': 'NotoSerifDevanagari', 'ta': 'NotoSerifTamil'};

  /// Reading/UI text: Inter first, then the script's Noto Sans for Indic letters.
  static List<String> sansFallback(String lang) => [_sans[lang]!, ..._sans.values.where((f) => f != _sans[lang])];

  /// Headings: Cormorant for Latin, the script's Noto Serif for Indic letters.
  static List<String> serifFallback(String lang) => [_serif[lang]!, ..._serif.values.where((f) => f != _serif[lang])];

  static String sansFor(String lang) => _sans[lang]!;
  static String serifFor(String lang) => _serif[lang]!;
}
