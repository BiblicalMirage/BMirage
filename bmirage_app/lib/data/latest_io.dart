import 'dart:io';

/// The newest published release number, read from GitHub's releases/latest redirect
/// (…/releases/tag/app-v12 → 12). No API key, no rate-limited API. Null when offline.
Future<int?> latestRelease(String url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final req = await client.headUrl(Uri.parse(url))..followRedirects = false;
    final res = await req.close().timeout(const Duration(seconds: 10));
    await res.drain<void>();
    final m = RegExp(r'app-v(\d+)').firstMatch(res.headers.value(HttpHeaders.locationHeader) ?? '');
    return m == null ? null : int.parse(m.group(1)!);
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
