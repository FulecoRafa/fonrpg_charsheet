import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/dice_roller.dart';

/// Opens a full dice-roll modal centred on screen.
///
/// Shows one animated tile per die, then a breakdown row and a bold total
/// once all dice have settled. A "Roll Again" button replays the animation.
class DiceRollModal extends StatefulWidget {
  final String notation;
  final String sourceName; // e.g. "Fireball" or "Enchanted Shortsword"
  final Color accentColor;
  final bool isDark;

  const DiceRollModal({
    super.key,
    required this.notation,
    required this.sourceName,
    required this.accentColor,
    required this.isDark,
  });

  static void show(
    BuildContext context, {
    required String notation,
    required String sourceName,
    required Color accentColor,
    required bool isDark,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 220),
      transitionBuilder: (_, anim, _, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: anim, child: child),
      ),
      pageBuilder: (_, _, _) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Material(
            color: Colors.transparent,
            child: DiceRollModal(
              notation: notation,
              sourceName: sourceName,
              accentColor: accentColor,
              isDark: isDark,
            ),
          ),
        ),
      ),
    );
  }

  @override
  State<DiceRollModal> createState() => _DiceRollModalState();
}

class _DiceRollModalState extends State<DiceRollModal> {
  late DiceResult _result;
  int _settledCount = 0;
  bool _showTotal = false;
  int _generation = 0; // incremented on "Roll Again" to force die rebuild

  @override
  void initState() {
    super.initState();
    _result = DiceRoller.rollDetailed(widget.notation);
  }

  void _onDieSettled() {
    setState(() => _settledCount++);
    if (_settledCount >= _result.count) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) setState(() => _showTotal = true);
      });
    }
  }

  void _rollAgain() {
    setState(() {
      _result = DiceRoller.rollDetailed(widget.notation);
      _settledCount = 0;
      _showTotal = false;
      _generation++;
    });
  }

  bool get _allSettled => _settledCount >= _result.count;

  // Die tile size adapts to count so they always fit
  double get _dieSize {
    if (_result.count <= 3) return 80;
    if (_result.count <= 6) return 68;
    return 56;
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.isDark ? const Color(0xFF16162A) : Colors.white;
    final accent = widget.accentColor;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.25),
            blurRadius: 40,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ─────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: accent.withValues(alpha: 0.15)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🎲  DICE ROLL',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 2.5,
                          fontWeight: FontWeight.bold,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.sourceName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: widget.isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close,
                      color: accent.withValues(alpha: 0.6), size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              children: [
                // ── Notation label ─────────────────────────────────
                Text(
                  _result.notation,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: accent.withValues(alpha: 0.7),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 20),

                // ── Dice grid ───────────────────────────────────────
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: List.generate(_result.count, (i) {
                    // Stagger settle time: each die waits an extra 100ms
                    final settleMs = 800 + i * 110;
                    return _DieWidget(
                      key: ValueKey('die_${i}_$_generation'),
                      finalValue: _result.rolls[i],
                      sides: _result.sides,
                      settleAfter: Duration(milliseconds: settleMs),
                      accentColor: accent,
                      isDark: widget.isDark,
                      size: _dieSize,
                      onSettled: _onDieSettled,
                    );
                  }),
                ),

                const SizedBox(height: 20),

                // ── Breakdown row ───────────────────────────────────
                AnimatedOpacity(
                  opacity: _allSettled ? 1 : 0,
                  duration: const Duration(milliseconds: 350),
                  child: _BreakdownRow(
                    result: _result,
                    accent: accent,
                    isDark: widget.isDark,
                  ),
                ),

                const SizedBox(height: 12),

                // ── Total ───────────────────────────────────────────
                AnimatedOpacity(
                  opacity: _showTotal ? 1 : 0,
                  duration: const Duration(milliseconds: 400),
                  child: AnimatedScale(
                    scale: _showTotal ? 1 : 0.7,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.2),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'TOTAL',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 3,
                              color: accent.withValues(alpha: 0.7),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_result.total}',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: accent,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ── Roll Again button ────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: accent),
                    onPressed: _rollAgain,
                    icon: const Text('🎲', style: TextStyle(fontSize: 16)),
                    label: const Text(
                      'Roll Again',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Individual animated die ──────────────────────────────────────────────────

class _DieWidget extends StatefulWidget {
  final int finalValue;
  final int sides;
  final Duration settleAfter;
  final Color accentColor;
  final bool isDark;
  final double size;
  final VoidCallback onSettled;

  const _DieWidget({
    super.key,
    required this.finalValue,
    required this.sides,
    required this.settleAfter,
    required this.accentColor,
    required this.isDark,
    required this.size,
    required this.onSettled,
  });

  @override
  State<_DieWidget> createState() => _DieWidgetState();
}

class _DieWidgetState extends State<_DieWidget>
    with SingleTickerProviderStateMixin {
  static final _rng = Random();

  int _displayed = 1;
  bool _settled = false;
  Timer? _rollTimer;
  Timer? _settleTimer;

  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _displayed = _rng.nextInt(widget.sides) + 1;

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _glowAnim = CurvedAnimation(parent: _glowCtrl, curve: Curves.easeOut);

    // Cycle random numbers while rolling
    _rollTimer = Timer.periodic(const Duration(milliseconds: 65), (_) {
      if (!_settled && mounted) {
        setState(() => _displayed = _rng.nextInt(widget.sides) + 1);
      }
    });

    // Settle at the designated time
    _settleTimer = Timer(widget.settleAfter, () {
      if (!mounted) return;
      _rollTimer?.cancel();
      setState(() {
        _displayed = widget.finalValue;
        _settled = true;
      });
      _glowCtrl.forward();
      widget.onSettled();
    });
  }

  @override
  void dispose() {
    _rollTimer?.cancel();
    _settleTimer?.cancel();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, _) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.size * 0.18),
            color: _settled
                ? widget.accentColor.withValues(alpha: 0.15 * _glowAnim.value)
                : (widget.isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.04)),
            border: Border.all(
              color: _settled
                  ? widget.accentColor
                      .withValues(alpha: 0.5 + 0.4 * _glowAnim.value)
                  : Colors.grey.withValues(alpha: 0.3),
              width: _settled ? 2 : 1,
            ),
            boxShadow: _settled
                ? [
                    BoxShadow(
                      color: widget.accentColor
                          .withValues(alpha: 0.45 * _glowAnim.value),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 60),
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: Text(
                '$_displayed',
                key: ValueKey(_displayed),
                style: TextStyle(
                  fontSize: widget.size * 0.44,
                  fontWeight: FontWeight.bold,
                  color: _settled
                      ? widget.accentColor
                      : (widget.isDark
                          ? Colors.white38
                          : Colors.black26),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Breakdown row ────────────────────────────────────────────────────────────

class _BreakdownRow extends StatelessWidget {
  final DiceResult result;
  final Color accent;
  final bool isDark;

  const _BreakdownRow({
    required this.result,
    required this.accent,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final dimColor = isDark ? Colors.white38 : Colors.black38;

    // Build: [die1] + [die2] + … + modifier = subtotal
    final parts = <Widget>[];

    for (int i = 0; i < result.rolls.length; i++) {
      if (i > 0) {
        parts.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('+', style: TextStyle(color: dimColor, fontSize: 13)),
        ));
      }
      parts.add(_pill('${result.rolls[i]}', accent));
    }

    if (result.modifier != 0) {
      parts.add(Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          result.modifier > 0 ? '+' : '−',
          style: TextStyle(color: dimColor, fontSize: 13),
        ),
      ));
      parts.add(_pill('${result.modifier.abs()}', Colors.grey));
    }

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 0,
      runSpacing: 4,
      children: parts,
    );
  }

  Widget _pill(String label, Color color) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 0.5),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      );
}
