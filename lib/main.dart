import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/character_sheet_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const FonRPGApp(),
    ),
  );
}

class FonRPGApp extends StatelessWidget {
  const FonRPGApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return MaterialApp(
      title: 'FoN RPG — Character Sheet',
      debugShowCheckedModeBanner: false,
      themeMode: appState.themeMode,
      theme: AppTheme.light(appState.accentColor),
      darkTheme: AppTheme.dark(appState.accentColor),
      home: const CharacterSheetScreen(),
    );
  }
}
