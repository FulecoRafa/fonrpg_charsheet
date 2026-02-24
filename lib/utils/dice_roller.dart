import 'dart:math';

/// A single roll result broken down by individual die.
class DiceResult {
  final int count;
  final int sides;
  final int modifier;
  final List<int> rolls; // individual results, length == count

  const DiceResult({
    required this.count,
    required this.sides,
    required this.modifier,
    required this.rolls,
  });

  int get total => rolls.fold(0, (s, r) => s + r) + modifier;

  String get notation {
    final mod = modifier == 0
        ? ''
        : modifier > 0
            ? '+$modifier'
            : '$modifier';
    return '${count}d$sides$mod';
  }
}

class DiceRoller {
  static final _rng = Random();
  static final _pattern =
      RegExp(r'^(\d*)d(\d+)([+-]\d+)?$', caseSensitive: false);

  /// Rolls [notation] and returns a [DiceResult] with individual die values.
  static DiceResult rollDetailed(String notation) {
    final m = _pattern.firstMatch(notation.trim());
    if (m == null) {
      return const DiceResult(count: 1, sides: 6, modifier: 0, rolls: [1]);
    }
    final count = int.tryParse(m.group(1) ?? '1') ?? 1;
    final sides = int.tryParse(m.group(2) ?? '6') ?? 6;
    final modifier = int.tryParse(m.group(3) ?? '0') ?? 0;

    final rolls = [
      for (int i = 0; i < count.clamp(1, 20); i++) _rng.nextInt(sides) + 1
    ];
    return DiceResult(count: count, sides: sides, modifier: modifier, rolls: rolls);
  }

  /// Rolls [notation] and returns only the total (kept for backwards compat).
  static int roll(String notation) => rollDetailed(notation).total;

  static bool isValid(String notation) => _pattern.hasMatch(notation.trim());
}
