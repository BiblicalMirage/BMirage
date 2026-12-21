import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How content is shown: regional language, English, or both stacked.
enum ReadMode { regional, english, both }

class AppState extends ChangeNotifier {
  SharedPreferences? _p;
  String? lang; // null until the user picks one
  ThemeMode themeMode = ThemeMode.system;
  double textScale = 1.0;
  ReadMode readMode = ReadMode.both;
  final Set<String> bookmarks = {};

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    lang = _p!.getString('lang');
    themeMode = ThemeMode.values[_p!.getInt('theme') ?? 0];
    textScale = _p!.getDouble('scale') ?? 1.0;
    readMode = ReadMode.values[_p!.getInt('read') ?? 2];
    bookmarks.addAll(_p!.getStringList('marks') ?? const []);
  }

  void setLang(String l) { lang = l; _p?.setString('lang', l); notifyListeners(); }
  void setTheme(ThemeMode m) { themeMode = m; _p?.setInt('theme', m.index); notifyListeners(); }
  void setScale(double s) { textScale = s.clamp(.85, 1.4); _p?.setDouble('scale', textScale); notifyListeners(); }
  void setRead(ReadMode m) { readMode = m; _p?.setInt('read', m.index); notifyListeners(); }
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
