import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/app_state.dart';
import 'data/updater.dart';
import 'screens/contra.dart';
import 'screens/gospels.dart';
import 'screens/home.dart';
import 'screens/onboarding.dart';
import 'screens/boothulu.dart';
import 'screens/settings.dart';
import 'l10n/strings.dart';
import 'theme/app_theme.dart';
import 'theme/tokens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  unawaited(Updater.init());
  runApp(BMirageApp(state: state));
}

class BMirageApp extends StatelessWidget {
  final AppState state;
  const BMirageApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final lang = state.lang ?? 'te';
          return MaterialApp(
            title: 'Biblical Mirage',
            debugShowCheckedModeBanner: false,
            themeMode: state.themeMode,
            theme: buildTheme(DC.day, lang),
            darkTheme: buildTheme(DC.night, lang),
            builder: (c, child) {
              final dark = Theme.of(c).brightness == Brightness.dark;
              SystemChrome.setSystemUIOverlayStyle((dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                  .copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent));
              return MediaQuery(
                data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(state.textScale)),
                child: child!,
              );
            },
            home: state.lang == null ? const Onboarding() : const Shell(),
          );
        },
      ),
    );
  }
}

/// Bottom-tab shell. Each tab keeps its own navigation stack.
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int _i = 0;
  final _keys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Updater.askNotificationPermission();
      if (mounted) Updater.checkOnStart(context);
    });
  }

  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed && mounted) Updater.checkOnStart(context);
  }

  void go(int i) {
    if (i == _i) { _keys[i].currentState?.popUntil((r) => r.isFirst); } else { setState(() => _i = i); }
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!;
    final pages = [const HomeScreen(), const ContraTopics(), const GospelList(), const BoothuluList(), const SettingsScreen()];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = _keys[_i].currentState!;
        if (nav.canPop()) { nav.pop(); } else if (_i != 0) { setState(() => _i = 0); } else { SystemNavigator.pop(); }
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(index: _i, children: [
          for (var k = 0; k < pages.length; k++)
            Navigator(key: _keys[k], onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => pages[k])),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: go,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.auto_awesome_outlined), selectedIcon: const Icon(Icons.auto_awesome), label: S.navWords(lang)[0]),
            NavigationDestination(icon: const Icon(Icons.balance_outlined), selectedIcon: const Icon(Icons.balance), label: S.navWords(lang)[1]),
            NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: S.navWords(lang)[2]),
            NavigationDestination(icon: const Icon(Icons.local_fire_department_outlined), selectedIcon: const Icon(Icons.local_fire_department), label: S.navWords(lang)[3]),
            NavigationDestination(icon: const Icon(Icons.tune_rounded), label: S.navWords(lang)[4]),
          ],
        ),
      ),
    );
  }
}
