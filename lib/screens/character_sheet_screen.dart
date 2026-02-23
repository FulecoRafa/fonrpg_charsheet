import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/character.dart';
import '../providers/app_state.dart';
import '../widgets/animated_gauge.dart';
import '../widgets/character_avatar_section.dart';
import '../widgets/feature_points.dart';
import 'tabs/items_tab.dart';
import 'tabs/magic_tab.dart';
import 'tabs/weapons_tab.dart';

class CharacterSheetScreen extends StatelessWidget {
  const CharacterSheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final accentColor = appState.accentColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'CHARACTER SHEET',
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 3,
            fontWeight: FontWeight.bold,
            color: accentColor,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              appState.themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              color: accentColor,
              size: 20,
            ),
            tooltip: 'Toggle Theme',
            onPressed: appState.toggleTheme,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── TOP HALF ──────────────────────────────────────────────
            _CharacterHeader(character: appState.character),
            _AccentDivider(color: accentColor),
            // ── BOTTOM HALF ───────────────────────────────────────────
            const Expanded(child: _BottomTabs()),
          ],
        ),
      ),
    );
  }
}

// ─── Character header (top half) ────────────────────────────────────────────

class _CharacterHeader extends StatelessWidget {
  final Character character;

  const _CharacterHeader({required this.character});

  @override
  Widget build(BuildContext context) {
    final accentColor = context.watch<AppState>().accentColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.29,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: isDark ? 0.07 : 0.04),
            Colors.transparent,
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ① Avatar + name + element badges (tap to edit each)
          Expanded(
            flex: 5,
            child: CharacterAvatarSection(character: character),
          ),
          // ② HP and Sanity gauges
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedGauge(
                      label: 'HP',
                      currentValue: character.currentHealth,
                      maxValue: character.maxHealth,
                      primaryColor: const Color(0xFFEF5350),
                      secondaryColor: const Color(0xFFB71C1C),
                    ),
                  ),
                  Expanded(
                    child: AnimatedGauge(
                      label: 'SAN',
                      currentValue: character.currentSanity,
                      maxValue: character.maxSanity,
                      primaryColor: const Color(0xFF42A5F5),
                      secondaryColor: const Color(0xFF0D47A1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // ③ Feature points
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: FeaturePointsList(
                stats: {
                  'INT': character.intelligence,
                  'CLR': character.clarity,
                  'PHY': character.physical,
                  'CHA': character.charisma,
                  'PSI': character.psique,
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentDivider extends StatelessWidget {
  final Color color;

  const _AccentDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            color.withValues(alpha: 0.6),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

// ─── Bottom tab area ─────────────────────────────────────────────────────────

class _BottomTabs extends StatelessWidget {
  const _BottomTabs();

  @override
  Widget build(BuildContext context) {
    final accentColor = context.watch<AppState>().accentColor;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            indicatorColor: accentColor,
            labelColor: accentColor,
            unselectedLabelColor: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.45),
            indicatorWeight: 2.5,
            tabs: const [
              _TabLabel(emoji: '🎒', text: 'ITEMS'),
              _TabLabel(emoji: '✨', text: 'MAGIC'),
              _TabLabel(emoji: '⚔️', text: 'WEAPONS'),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [
                ItemsTab(),
                MagicTab(),
                WeaponsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  final String emoji;
  final String text;

  const _TabLabel({required this.emoji, required this.text});

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
