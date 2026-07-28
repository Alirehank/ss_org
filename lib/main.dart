import 'package:flutter/material.dart';
import 'package:provider/provider.dart' hide Locator;

import 'di/locator.dart';
import 'presentation/viewmodels/home_viewmodel.dart';
import 'presentation/views/home_view.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Wire up all dependencies
  Locator.instance.setup();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Locator.instance;

    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(
        getCounts: loc.getCategoryCounts,
        scan: loc.scanScreenshots,
      ),
      child: MaterialApp(
        title: 'Screenshot Organizer',
        debugShowCheckedModeBanner: false,

        // ── Light Theme ──
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF6C63FF),
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: const Color(0xFFF5F5FA),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            scrolledUnderElevation: 1,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        // ── Dark Theme ──
        darkTheme: ThemeData(
          colorSchemeSeed: const Color(0xFF6C63FF),
          useMaterial3: true,
          brightness: Brightness.dark,
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            scrolledUnderElevation: 1,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        themeMode: ThemeMode.system,
        home: const HomeView(),
      ),
    );
  }
}