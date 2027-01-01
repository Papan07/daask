import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_shell.dart';
import 'state/study_store.dart';
import 'theme/bandra_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final prefs = await SharedPreferences.getInstance();
  final store = StudyStore(prefs);
  runApp(DaaskStudyTrackerApp(store: store));
}

class DaaskStudyTrackerApp extends StatelessWidget {
  const DaaskStudyTrackerApp({super.key, required this.store});

  final StudyStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Daask – GATE & DSA Study Tracker',
          debugShowCheckedModeBanner: false,
          theme: buildBandraTheme(),
          darkTheme: buildBandraDarkTheme(),
          themeMode: store.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: HomeShell(store: store),
        );
      },
    );
  }
}
