import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Loads the bundled content (`assets/data/<lang>/<name>.json`) once and keeps it.
class Repo {
  static final _cache = <String, Future<dynamic>>{};

  static Future<dynamic> _load(String lang, String name) => _cache.putIfAbsent('$lang/$name', () async {
        final raw = await rootBundle.loadString('assets/data/$lang/$name.json');
        return raw.length > 200000 ? compute(jsonDecode, raw) : jsonDecode(raw);
      });

  static Future<Map<String, dynamic>> hub(String l) async => Map<String, dynamic>.from(await _load(l, 'hub'));
  static Future<List> catalog(String l) async => List.from(await _load(l, 'catalog'));
  static Future<Map<String, dynamic>> contra(String l) async => Map<String, dynamic>.from((await _load(l, 'contra'))['CONTRA']);
  static Future<Map<String, dynamic>> verses(String l) async => Map<String, dynamic>.from(await _load(l, 'verses'));
  static Future<Map<String, dynamic>> gospels(String l) async => Map<String, dynamic>.from(await _load(l, 'gospels'));
  static Future<Map<String, dynamic>> pamphlets(String l) async => Map<String, dynamic>.from(await _load(l, 'pamphlets'));
  static Future<List> boothulu(String l) async => List.from(await _load(l, 'boothulu'));
  static Future<Map<String, dynamic>> family(String l) async => Map<String, dynamic>.from(await _load(l, 'family'));
  static Future<List> search(String l) async => List.from(await _load(l, 'search'));
  static Future<Map<String, dynamic>> kinship(String l) async => Map<String, dynamic>.from(await _load(l, 'kinship'));
}

/// Bible links that match the website: Bible Gateway (English, KJV) and Sajeeva Vahini (regional).
class BibleLinks {
  static const books = ['Genesis', 'Exodus', 'Leviticus', 'Numbers', 'Deuteronomy', 'Joshua', 'Judges', 'Ruth', '1 Samuel', '2 Samuel',
    '1 Kings', '2 Kings', '1 Chronicles', '2 Chronicles', 'Ezra', 'Nehemiah', 'Esther', 'Job', 'Psalms', 'Proverbs', 'Ecclesiastes',
    'Song of Solomon', 'Isaiah', 'Jeremiah', 'Lamentations', 'Ezekiel', 'Daniel', 'Hosea', 'Joel', 'Amos', 'Obadiah', 'Jonah', 'Micah',
    'Nahum', 'Habakkuk', 'Zephaniah', 'Haggai', 'Zechariah', 'Malachi', 'Matthew', 'Mark', 'Luke', 'John', 'Acts', 'Romans',
    '1 Corinthians', '2 Corinthians', 'Galatians', 'Ephesians', 'Philippians', 'Colossians', '1 Thessalonians', '2 Thessalonians',
    '1 Timothy', '2 Timothy', 'Titus', 'Philemon', 'Hebrews', 'James', '1 Peter', '2 Peter', '1 John', '2 John', '3 John', 'Jude', 'Revelation'];
  static const _sv = {'te': 0, 'kn': 21, 'hi': 18, 'ta': 42};
  static final _re = RegExp(r'^((?:[123] )?[A-Z][A-Za-z]+(?: of [A-Z][a-z]+)?)\s+(\d+)(?::(\d+))?');

  static String gateway(String ref) =>
      'https://www.biblegateway.com/passage/?search=${Uri.encodeComponent(ref.replaceAll('–', '-'))}&version=KJV';

  static String? regional(String ref, String lang) {
    final m = _re.firstMatch(ref);
    if (m == null) return null;
    final book = m.group(1)!, ch = m.group(2)!, vs = m.group(3) ?? '1';
    if (lang == 'te') {
      final low = book.toLowerCase();
      final slug = ({'psalm': 'psalms', 'song of songs': 'song-of-solomon'}[low] ?? low).replaceAll(' ', '-');
      return 'https://www.sajeevavahini.com/mobile-bible/telugu-bible-bsi/$slug/$ch/$vs';
    }
    final n = books.indexOf(book) + 1;
    if (n == 0) return null;
    return 'https://sajeevavahini.com/bible/?booknumber=$n&chapterid=$ch&b1=${_sv[lang]}&b2=1&versenumber=$vs';
  }
}
