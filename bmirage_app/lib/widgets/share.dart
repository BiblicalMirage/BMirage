import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_state.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';

/// Copy and share for any verse, reference or contradiction in the app.
/// Share opens Android's own share sheet (WhatsApp, Telegram, SMS, mail…); where that is
/// not available (iPhone build, tests) it copies the text instead.
const _share = MethodChannel('bmirage/share');

/// The website page for one direct contradiction (`#i=id`), in the reading language's copy of the site.
String siteLink(String lang, [String? id]) {
  final base = 'https://biblicalmirage.github.io/BMirage/${lang == 'te' ? '' : '$lang/'}';
  return id == null ? base : '${base}direct.html#i=$id';
}

void _toast(BuildContext c, String msg) {
  final m = ScaffoldMessenger.maybeOf(c);
  m?..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(milliseconds: 1600)));
}

Future<void> copyText(BuildContext c, String text) async {
  final lang = AppScope.read(c).lang ?? 'te';
  await Clipboard.setData(ClipboardData(text: text));
  if (c.mounted) _toast(c, '✓ ${S.r(lang, 'copied')}');
}

Future<void> shareText(BuildContext c, String text, {String? subject}) async {
  try {
    await _share.invokeMethod('share', {'text': text});
  } on MissingPluginException {
    if (c.mounted) await copyText(c, text);
  } on PlatformException {
    if (c.mounted) await copyText(c, text);
  }
}

/// "📋 Copy   📤 Share" — two small buttons; [text] is built only when tapped.
class ShareRow extends StatelessWidget {
  final String Function() text; final String? subject; final Color? color;
  const ShareRow({super.key, required this.text, this.subject, this.color});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang ?? 'te'; final col = color ?? d.gold;
    Widget b(IconData i, String k, VoidCallback onTap) => Padding(padding: const EdgeInsets.only(left: 6), child: OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 40), padding: const EdgeInsets.symmetric(horizontal: 12),
          side: BorderSide(color: col.withValues(alpha: .6)), shape: const StadiumBorder()),
      icon: Icon(i, size: 17, color: col),
      label: Text(S.r(lang, k), style: T.label(context, lang: lang, size: 13, color: d.ink, w: 650)),
    ));
    // Wrap, not Row: long words (Tamil) at large text sizes drop the second button to a new line.
    return Align(alignment: Alignment.centerRight, child: Wrap(alignment: WrapAlignment.end, runSpacing: 6, children: [
      b(Icons.copy_rounded, 'copy', () => copyText(context, text())),
      b(Icons.share_rounded, 'share', () => shareText(context, text(), subject: subject)),
    ]));
  }
}

/// Small icon-only copy + share pair, for tight places (each verse quote).
class ShareIcons extends StatelessWidget {
  final String Function() text; final Color? color;
  const ShareIcons({super.key, required this.text, this.color});
  @override
  Widget build(BuildContext context) {
    final d = DC.of(context); final lang = AppScope.of(context).lang ?? 'te'; final col = color ?? d.muted;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(tooltip: S.r(lang, 'copy'), visualDensity: VisualDensity.compact, constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          icon: Icon(Icons.copy_rounded, size: 17, color: col), onPressed: () => copyText(context, text())),
      IconButton(tooltip: S.r(lang, 'share'), visualDensity: VisualDensity.compact, constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          icon: Icon(Icons.share_rounded, size: 17, color: col), onPressed: () => shareText(context, text())),
    ]);
  }
}
