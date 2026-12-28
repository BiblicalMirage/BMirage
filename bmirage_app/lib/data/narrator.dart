import 'dart:async';
import 'package:flutter/services.dart';
import '../l10n/strings.dart';

/// Reads text aloud with the phone's own text-to-speech voice (Android), in the reading
/// language. Where there is no voice (iPhone build, tests, a language the phone has not
/// installed) [speak] returns false at once and nothing is read.
class Narrator {
  static const _ch = MethodChannel('bmirage/voice');
  static final _waiting = <String, Completer<void>>{};
  static bool _ready = false;
  static int _n = 0;
  static int _gen = 0; // bumped by stop(), so a stopped reading ends quietly

  /// Narration on or off, kept while the app is open.
  static bool on = true;

  static void _setup() {
    if (_ready) return;
    _ready = true;
    _ch.setMethodCallHandler((c) async {
      if (c.method == 'done') _waiting.remove(c.arguments)?.complete();
    });
  }

  static String locale(String lang) => S.ui == 'en' ? 'en-IN' : (S.speech[lang] ?? 'en-IN');

  /// Reads [text]; the future ends when the voice has finished (or was stopped).
  static Future<bool> speak(String text, String lang) async {
    if (text.trim().isEmpty) return false;
    _setup();
    final id = 'u${_n++}';
    final done = Completer<void>();
    _waiting[id] = done;
    try {
      final ok = await _ch.invokeMethod<bool>('speak', {'text': text, 'lang': locale(lang), 'id': id, 'rate': .95}) ?? false;
      if (!ok) { _waiting.remove(id); return false; }
    } on MissingPluginException {
      _waiting.remove(id); return false;
    } on PlatformException {
      _waiting.remove(id); return false;
    }
    await done.future;
    return true;
  }

  /// Reads [parts] one after another, calling [onPart] as each one starts (the screen
  /// shows and highlights that part). False if there is no voice for the language.
  static Future<bool> speakParts(List<String> parts, String lang, void Function(int) onPart) async {
    final gen = _gen;
    var spoke = false;
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].trim().isEmpty) continue;
      onPart(i);
      final ok = await speak(parts[i], lang);
      if (gen != _gen) return true; // stopped: the caller has moved on
      if (!ok) return spoke;
      spoke = true;
    }
    return spoke;
  }

  static Future<void> stop() async {
    _gen++;
    for (final c in _waiting.values) { if (!c.isCompleted) c.complete(); }
    _waiting.clear();
    try { await _ch.invokeMethod('stop'); } on MissingPluginException { /* no voice here */ } on PlatformException { /* ignore */ }
  }
}
