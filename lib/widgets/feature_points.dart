import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class FeaturePointsList extends StatelessWidget {
  final Map<String, int> stats;
  final int maxDots;

  const FeaturePointsList({
    super.key,
    required this.stats,
    this.maxDots = 5,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = context.watch<AppState>().accentColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: stats.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3.5),
          child: _StatRow(
            label: entry.key,
            value: entry.value,
            maxDots: maxDots,
            accentColor: accentColor,
            isDark: isDark,
          ),
        );
      }).toList(),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final int value;
  final int maxDots;
  final Color accentColor;
  final bool isDark;

  const _StatRow({
    required this.label,
    required this.value,
    required this.maxDots,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 30,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.6)
                  : Colors.black.withValues(alpha: 0.5),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Wrap(
            spacing: 3,
            runSpacing: 2,
            children: List.generate(maxDots, (i) {
              final filled = i < value;
              return Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled
                      ? accentColor
                      : accentColor.withValues(alpha: 0.0),
                  border: Border.all(
                    color: filled
                        ? accentColor
                        : accentColor.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                  boxShadow: filled
                      ? [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.45),
                            blurRadius: 4,
                            spreadRadius: 0.5,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: accentColor,
          ),
        ),
      ],
    );
  }
}
