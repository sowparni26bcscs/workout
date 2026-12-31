import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const seed = Color(0xFF1F2A44);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        cardTheme: const CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(color: Color(0xFF171D2D), fontWeight: FontWeight.w800),
          titleLarge: TextStyle(color: Color(0xFF171D2D), fontWeight: FontWeight.w800),
          titleMedium: TextStyle(color: Color(0xFF171D2D), fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(color: Color(0xFF697188)),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF101718),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
        ),
      );
}
