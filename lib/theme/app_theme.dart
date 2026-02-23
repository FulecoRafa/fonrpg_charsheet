import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light(Color seedColor) {
    final cs = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      brightness: Brightness.light,
      // Warm parchment background
      scaffoldBackgroundColor: const Color(0xFFF2EDE4),
      cardTheme: CardThemeData(
        elevation: 2,
        color: const Color(0xFFFAF7F0),
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF2EDE4),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: seedColor,
        labelColor: seedColor,
        unselectedLabelColor: Colors.grey[500],
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: seedColor.withValues(alpha: 0.15),
      ),
    );
  }

  static ThemeData dark(Color seedColor) {
    final cs = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      brightness: Brightness.dark,
      // Deep cosmic dark background
      scaffoldBackgroundColor: const Color(0xFF0C0C14),
      cardTheme: CardThemeData(
        elevation: 4,
        color: const Color(0xFF16162A),
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0C0C14),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: seedColor,
        labelColor: seedColor,
        unselectedLabelColor: Colors.grey[600],
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: seedColor.withValues(alpha: 0.2),
      ),
    );
  }
}
