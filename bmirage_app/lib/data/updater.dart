import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ota_update/ota_update.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';
import 'app_state.dart';
import 'latest_stub.dart' if (dart.library.io) 'latest_io.dart';

const _latestUrl = 'https://github.com/BiblicalMirage/BMirage/releases/latest';
const _task = 'bmirage-update-check';
const _notifiedKey = 'updateNotified', _laterKey = 'updateLater', _askedKey = 'notifyAsked';

/// Background check (Android WorkManager, about every 6 hours, only with internet):
/// when a newer release exists, the phone shows a notification. Tapping it opens the app,
/// which then offers the update.
@pragma('vm:entry-point')
void updateCheckCallback() {
  Workmanager().executeTask((task, input) async {
    try {
      final latest = await latestRelease(_latestUrl);
      if (latest == null || latest <= Updater.current) return true;
      final p = await SharedPreferences.getInstance();
      if ((p.getInt(_notifiedKey) ?? 0) >= latest) return true; // one notification per version
      final lang = p.getString('lang') ?? 'te';
      final english = p.getInt('read2') == ReadMode.english.index;
      S.sync(choice: english ? 'en' : lang, dataLang: lang, alsoEnglish: false);
      await Updater._notify(latest);
      await p.setInt(_notifiedKey, latest);
    } catch (_) {}
    return true;
  });
}

/// In-app update. CI builds each APK with --dart-define=APP_RELEASE=N (the run number) and publishes it
/// as GitHub release app-vN. The app compares N with the newest release:
///  - on every open and every return to the app, it asks to update;
///  - in the background it posts a phone notification;
///  - "Update now" downloads the APK inside the app and opens Android's installer.
/// Same app id and signing key, so Android updates in place and keeps saved items and settings.
class Updater {
  static const current = int.fromEnvironment('APP_RELEASE');
  static const apkUrl = '$_latestUrl/download/BiblicalMirage.apk';
  static bool get supported => current > 0 && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static String get version => current > 0 ? '2.0.$current' : '2.0.0';

  static final _notes = FlutterLocalNotificationsPlugin();
  static bool _asking = false;
  static DateTime _lastCheck = DateTime(2000);

  /// Called once from main(): schedules the background check.
  static Future<void> init() async {
    if (!supported) return;
    try {
      await _notes.initialize(settings: const InitializationSettings(android: AndroidInitializationSettings('ic_stat_update')));
      await Workmanager().initialize(updateCheckCallback);
      await Workmanager().registerPeriodicTask(_task, _task,
          frequency: const Duration(hours: 6),
          constraints: Constraints(networkType: NetworkType.connected),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep);
    } catch (_) {}
  }

  /// Android 13+: ask once for permission to show notifications.
  static Future<void> askNotificationPermission() async {
    if (!supported) return;
    final p = await SharedPreferences.getInstance();
    if (p.getBool(_askedKey) ?? false) return;
    await p.setBool(_askedKey, true);
    try {
      await _notes.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    } catch (_) {}
  }

  static Future<void> _notify(int latest) async {
    final lang = S.ui == 'en' ? 'te' : S.ui;
    await _notes.initialize(settings: const InitializationSettings(android: AndroidInitializationSettings('ic_stat_update')));
    await _notes.show(
      id: 7,
      title: S.r(lang, 'updateTitle'),
      body: S.r(lang, 'updateBody').replaceAll('{v}', '2.0.$latest'),
      notificationDetails: NotificationDetails(android: AndroidNotificationDetails('updates', S.r(lang, 'updateNow'),
          channelDescription: 'New versions of Biblical Mirage', importance: Importance.high, priority: Priority.high,
          color: const Color(0xFFD9B45A), autoCancel: true)),
      payload: 'update',
    );
  }

  /// Every app open and every return to the app (at most once a minute).
  /// "Later" keeps quiet for that version for 12 hours.
  static Future<void> checkOnStart(BuildContext context) async {
    if (!supported || _asking || DateTime.now().difference(_lastCheck).inSeconds < 60) return;
    _lastCheck = DateTime.now();
    final latest = await latestRelease(_latestUrl);
    if (latest == null || latest <= current || !context.mounted) return;
    final p = await SharedPreferences.getInstance();
    final later = p.getString(_laterKey)?.split(':');
    if (later != null && later.length == 2 && int.tryParse(later[0]) == latest &&
        DateTime.now().millisecondsSinceEpoch - (int.tryParse(later[1]) ?? 0) < const Duration(hours: 12).inMilliseconds) {
      return;
    }
    if (!context.mounted) return;
    if (await _ask(context, latest) == false) await p.setString(_laterKey, '$latest:${DateTime.now().millisecondsSinceEpoch}');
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

  static Future<bool?> _ask(BuildContext context, int latest) async {
    _asking = true;
    final lang = AppScope.of(context).lang ?? 'te'; final d = DC.of(context);
    final reg = S.ui != 'en';
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      backgroundColor: d.surface,
      icon: Icon(Icons.system_update_rounded, color: d.gold, size: 34),
      title: Text(S.r(lang, 'updateTitle'), textAlign: TextAlign.center, style: T.title(c, regional: reg, lang: lang, size: 21)),
      content: Text(S.r(lang, 'updateBody').replaceAll('{v}', '2.0.$latest'), style: T.body(c, regional: reg, lang: lang, size: 15)),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false),
            child: Text(S.r(lang, 'later'), style: T.label(c, lang: lang, size: 15, color: d.muted, w: 600))),
        GoldButton(text: S.r(lang, 'updateNow'), icon: Icons.download_rounded, onPressed: () => Navigator.pop(c, true)),
      ],
    ));
    if (ok == true && context.mounted) await _install(context, lang);
    _asking = false;
    return ok;
  }

  /// Downloads the new APK with a progress dialog, then Android shows its "Install" screen.
  /// If anything fails, the browser download is the fallback.
  static Future<void> _install(BuildContext context, String lang) async {
    final progress = ValueNotifier<int?>(null);
    final d = DC.of(context); final reg = S.ui != 'en';
    StreamSubscription<OtaEvent>? sub;
    var closed = false;
    void close() { if (!closed && context.mounted) { closed = true; Navigator.of(context, rootNavigator: true).pop(); } }
    void fallback() { close(); openUrl(apkUrl); }
    showDialog<void>(context: context, barrierDismissible: false, builder: (c) => AlertDialog(
      backgroundColor: d.surface,
      title: Text(S.r(lang, 'downloading'), style: T.title(c, regional: reg, lang: lang, size: 20)),
      content: ValueListenableBuilder<int?>(valueListenable: progress, builder: (c, v, _) => Column(mainAxisSize: MainAxisSize.min, children: [
        LinearProgressIndicator(value: v == null ? null : v / 100, color: d.gold, backgroundColor: d.surface2, minHeight: 6, borderRadius: BorderRadius.circular(9)),
        const SizedBox(height: 12),
        Text(v == null ? '' : '$v%', style: T.label(c, lang: lang, size: 14, color: d.muted, w: 600)),
      ])),
    ));
    try {
      sub = OtaUpdate().execute(apkUrl, destinationFilename: 'BiblicalMirage.apk').listen((e) {
        switch (e.status) {
          case OtaStatus.DOWNLOADING: progress.value = int.tryParse(e.value ?? '');
          case OtaStatus.INSTALLING || OtaStatus.INSTALLATION_DONE: close(); sub?.cancel();
          case OtaStatus.ALREADY_RUNNING_ERROR: break;
          default: sub?.cancel(); fallback();
        }
      }, onError: (_) => fallback());
    } catch (_) {
      fallback();
    }
  }
}
