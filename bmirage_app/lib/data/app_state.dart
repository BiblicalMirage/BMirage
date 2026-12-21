import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/strings.dart';

/// How content is shown: regional language, English, or both stacked.
enum ReadMode { regional, english, both }

class AppState extends ChangeNotifier {
  SharedPreferences? _p;
  String? lang; // null until the user picks one
  ThemeMode themeMode = ThemeMode.system;
  double textScale = 1.0;
  ReadMode readMode = ReadMode.regional;
  final Set<String> bookmarks = {};

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    lang = _p!.getString('lang');
    themeMode = ThemeMode.values[_p!.getInt('theme') ?? 0];
    textScale = _p!.getDouble('scale') ?? 1.0;
    // 'read2': reading language from the 5-way choice (regional only by default)
    readMode = ReadMode.values[_p!.getInt('read2') ?? 0];
    bookmarks.addAll(_p!.getStringList('marks') ?? const []);
    _sync();
  }

  /// en / te / kn / hi / ta — what the user picked.
  String get choice => readMode == ReadMode.english ? 'en' : (lang ?? 'te');
  bool get alsoEnglish => readMode == ReadMode.both;

  void _sync() => S.sync(choice: choice, dataLang: lang ?? 'te', alsoEnglish: alsoEnglish);

  /// Pick a reading language. English keeps the last Indian language for verse links.
  void setChoice(String c) {
    if (c == 'en') { lang ??= 'te'; readMode = ReadMode.english; } else { lang = c; if (readMode == ReadMode.english) readMode = ReadMode.regional; }
    _p?.setString('lang', lang!); _p?.setInt('read2', readMode.index);
    _sync(); notifyListeners();
  }

  void setAlsoEnglish(bool v) { if (readMode == ReadMode.english) return; setRead(v ? ReadMode.both : ReadMode.regional); }

  void setLang(String l) => setChoice(l);
  void setTheme(ThemeMode m) { themeMode = m; _p?.setInt('theme', m.index); notifyListeners(); }
  void setScale(double s) { textScale = s.clamp(.85, 1.4); _p?.setDouble('scale', textScale); notifyListeners(); }
  void setRead(ReadMode m) { readMode = m; lang ??= 'te'; _p?.setInt('read2', m.index); _sync(); notifyListeners(); }
  void toggleMark(String id) {
    bookmarks.contains(id) ? bookmarks.remove(id) : bookmarks.add(id);
    _p?.setStringList('marks', bookmarks.toList());
    notifyListeners();
  }

  bool get showRegional => readMode != ReadMode.english;
  bool get showEnglish => readMode != ReadMode.regional;
}

/// Gives every widget below it access to [AppState].
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext c) => c.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
