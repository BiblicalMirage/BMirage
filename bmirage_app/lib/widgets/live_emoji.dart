import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/tokens.dart';

/// An emoji that moves: Google's Noto animated emoji (CC BY 4.0), fetched from
/// fonts.gstatic.com when the phone is online. Offline, in tests, or for an emoji Google
/// has not animated, the plain emoji is shown instead.
class LiveEmoji extends StatelessWidget {
  final String emoji; final double size;
  /// Fixed animation position 0–1 (video export draws frame by frame); null = play by itself.
  final double? progress;
  const LiveEmoji(this.emoji, {super.key, this.size = 56, this.progress});

  static final bool _testing = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// "👨‍👩‍👦" → "1f468_200d_1f469_200d_1f466" (variation selectors dropped), Google's file name.
  static String code(String e) => e.runes.where((r) => r != 0xFE0F).map((r) => r.toRadixString(16)).join('_');

  static String url(String e) => 'https://fonts.gstatic.com/s/e/notoemoji/latest/${code(e)}/lottie.json';

  @override
  Widget build(BuildContext context) {
    final still = Text(emoji, style: TextStyle(fontSize: size * .8, height: 1, fontFamilyFallback: Fonts.emoji));
    if (_testing) return SizedBox(width: size, height: size, child: Center(child: still));
    return SizedBox(width: size, height: size, child: Lottie.network(url(emoji), width: size, height: size, repeat: true,
        controller: progress == null ? null : AlwaysStoppedAnimation(progress!), animate: progress == null,
        frameBuilder: (c, child, comp) => comp == null ? Center(child: still) : child,
        errorBuilder: (c, e, s) => Center(child: still)));
  }
}

/// Emoji for a stick-figure scene when the script gives none.
const stickEmoji = <String, List<String>>{
  'argue': ['😠', '🤔', '❓'], 'read': ['📜', '🤔', '❓'], 'shrug': ['🤷', '😵‍💫', '❓'], 'sky': ['☀️', '🌍', '🤔'],
  'scale': ['⚖️', '😟', '❓'], 'prophet': ['🔮', '❌', '🤔'], 'history': ['🏛️', '⏳', '❓'], 'flood': ['🌧️', '🌊', '😮'],
  'war': ['⚔️', '💥', '😢'], 'count': ['🔢', '🤯', '❓'], 'cross': ['✝️', '🪨', '😮'], 'tree': ['🍎', '🐍', '😮'],
  'family': ['👪', '❓', '🤔'], 'walk': ['🏜️', '🚶', '❓'], 'king': ['👑', '🏰', '🤔'],
};
