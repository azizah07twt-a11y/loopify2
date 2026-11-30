import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/home_screen.dart';
import 'l10n/app_localizations.dart';
import 'services/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://gekzjmqhmfexmwhfyrbu.supabase.co',
    publishableKey:
        'sb_publishable_qu5M8g0pqd49DTLHKvPAxQ_LscfXN6E',
  );

  final settings = AppSettings();
  await settings.loadSettings();

  runApp(
    ChangeNotifierProvider<AppSettings>.value(
      value: settings,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Loopify',

      // ==========================================================
      // BAHASA GLOBAL
      // ==========================================================

      locale: Locale(settings.language),

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      supportedLocales: const [
        Locale('id'),
        Locale('en'),
        Locale('ms'),
        Locale('zh'),
      ],

      // ==========================================================
      // TEMA GLOBAL
      // ==========================================================

      themeMode: settings.themeMode,

      // ==========================================================
      // LIGHT THEME
      // ==========================================================

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Poppins',

        scaffoldBackgroundColor:
            const Color(0xFFF7F8FC),

        colorScheme: const ColorScheme.light(
          primary: Color(0xff2949A8),
          secondary: Color(0xff2949A8),
          surface: Colors.white,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        inputDecorationTheme:
            const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
        ),
      ),

      // ==========================================================
      // DARK THEME
      // ==========================================================

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Poppins',

        scaffoldBackgroundColor:
            const Color(0xff101114),

        colorScheme: const ColorScheme.dark(
          primary: Color(0xff5C7FEA),
          secondary: Color(0xff5C7FEA),
          surface: Color(0xff181A20),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xff101114),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),

        cardTheme: CardThemeData(
          color: const Color(0xff181A20),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        inputDecorationTheme:
            const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xff181A20),
        ),
      ),

      home: const HomeScreen(),
    );
  }
}