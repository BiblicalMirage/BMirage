import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';
import 'app_state.dart';
import 'latest_stub.dart' if (dart.library.io) 'latest_io.dart';

/// In-app update: compares this build's release number (set by CI with
/// --dart-define=APP_RELEASE=N, the CI run number) with the newest GitHub release and
/// asks the user to install it. The APK keeps the same id and key, so Android
/// updates in place and keeps saved items and settings.
class Updater {
  static const current = int.fromEnvironment('APP_RELEASE');
  static const _latestUrl = 'https://github.com/BiblicalMirage/BMirage/releases/latest';
  static const apkUrl = '$_latestUrl/download/BiblicalMirage.apk';
  static const _skipKey = 'skipUpdate', _lastKey = 'updateChecked';
  static bool get supported => current > 0 && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static String get version => current > 0 ? '2.0.$current' : '2.0.0';

  /// Startup check: at most every 6 hours, and quiet for a version the user put off with "Later"
  /// until a newer one comes out.
  static Future<void> checkOnStart(BuildContext context) async {
    if (!supported) return;
    final p = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - (p.getInt(_lastKey) ?? 0) < const Duration(hours: 6).inMilliseconds) return;
    final latest = await latestRelease(_latestUrl);
    if (latest == null) return;
    await p.setInt(_lastKey, now);
    if (latest <= current || latest <= (p.getInt(_skipKey) ?? 0) || !context.mounted) return;
    if (await _ask(context, latest) == false) await p.setInt(_skipKey, latest);
  }

  /// Settings button: always checks and always says what it found.
  static Future<void> checkNow(BuildContext context) async {
    final lang = AppScope.of(context).lang ?? 'te';
    final latest = supported ? await latestRelease(_latestUrl) : null;
    if (!context.mounted) return;
    if (latest != null && latest > current) { await _ask(context, latest); return; }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        S.r(lang, latest == null && supported ? 'updateFail' : 'upToDate'),
        style: T.body(context, regional: S.ui != 'en', lang: lang, size: 14.5, color: DC.of(context).bg))));
  }

  static Future<bool?> _ask(BuildContext context, int latest) {
    final lang = AppScope.of(context).lang ?? 'te'; final d = DC.of(context);
    final reg = S.ui != 'en';
    return showDialog<bool>(context: context, builder: (c) => AlertDialog(
      backgroundColor: d.surface,
      icon: Icon(Icons.system_update_rounded, color: d.gold, size: 34),
      title: Text(S.r(lang, 'updateTitle'), textAlign: TextAlign.center, style: T.title(c, regional: reg, lang: lang, size: 21)),
      content: Text(S.r(lang, 'updateBody').replaceAll('{v}', '2.0.$latest'), style: T.body(c, regional: reg, lang: lang, size: 15)),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false),
            child: Text(S.r(lang, 'later'), style: T.label(c, lang: lang, size: 15, color: d.muted, w: 600))),
        GoldButton(text: S.r(lang, 'updateNow'), icon: Icons.download_rounded, onPressed: () {
          Navigator.pop(c, true);
          openUrl(apkUrl);
        }),
      ],
    ));
  }
}
