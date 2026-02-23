import 'dart:math';

/// Parses dice notation like "2d6", "1d8+3", "3d4-1" and rolls the result.
class DiceRoller {
  static final _rng = Random();

  // Regex: optional count, 'd', sides, optional modifier
  static final _pattern = RegExp(r'^(\d*)d(\d+)([+-]\d+)?$', caseSensitive: false);

  /// Returns the rolled total, or 0 if [notation] is invalid.
  static int roll(String notation) {
    final m = _pattern.firstMatch(notation.trim());
    if (m == null) return 0;

    final count = int.tryParse(m.group(1) ?? '1') ?? 1;
    final sides = int.tryParse(m.group(2) ?? '1') ?? 1;
    final mod = int.tryParse(m.group(3) ?? '0') ?? 0;

    if (sides <= 0 || count <= 0) return 0;

    int total = mod;
    for (int i = 0; i < count; i++) {
      total += _rng.nextInt(sides) + 1;
    }
    return total;
  }

  /// Returns a human-readable label for [notation], e.g. "2d6+3".
  static bool isValid(String notation) =>
      _pattern.hasMatch(notation.trim());

  /// Rolls a single die with [sides] sides.
  static int rollSingle(int sides) => _rng.nextInt(sides) + 1;
}
