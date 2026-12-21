import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/ui.dart';
import 'app_state.dart';

/// Saves a PDF to the phone (Downloads/BiblicalMirage) through Android's download manager,
/// which shows progress in the notification shade. Anywhere else, or if that fails, the browser opens it.
class Downloads {
  static const _ch = MethodChannel('bmirage/download');

  static Future<void> pdf(BuildContext context, String url, {String? title}) async {
    final lang = AppScope.of(context).lang ?? 'te';
    final name = Uri.parse(url).pathSegments.last;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _ch.invokeMethod('download', {'url': url, 'name': name, 'title': title ?? 'Biblical Mirage · $name'});
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.r(lang, 'pdfSaving'),
              style: T.body(context, regional: S.ui != 'en', lang: lang, size: 14.5, color: DC.of(context).bg))));
        }
        return;
      } catch (_) {}
    }
    await openUrl(url);
  }
}
