import 'package:flutter/material.dart';

enum ElementType {
  fire,
  water,
  earth,
  wind,
  lightning,
  ice,
  light,
  dark,
  nature,
  shadow,
}

extension ElementTypeX on ElementType {
  String get label => switch (this) {
        ElementType.fire => 'Fire',
        ElementType.water => 'Water',
        ElementType.earth => 'Earth',
        ElementType.wind => 'Wind',
        ElementType.lightning => 'Lightning',
        ElementType.ice => 'Ice',
        ElementType.light => 'Light',
        ElementType.dark => 'Dark',
        ElementType.nature => 'Nature',
        ElementType.shadow => 'Shadow',
      };

  String get emoji => switch (this) {
        ElementType.fire => '🔥',
        ElementType.water => '💧',
        ElementType.earth => '🌍',
        ElementType.wind => '🌪️',
        ElementType.lightning => '⚡',
        ElementType.ice => '❄️',
        ElementType.light => '✨',
        ElementType.dark => '🌑',
        ElementType.nature => '🌿',
        ElementType.shadow => '🌙',
      };

  Color get accentColor => switch (this) {
        ElementType.fire => const Color(0xFFE53935),
        ElementType.water => const Color(0xFF1E88E5),
        ElementType.earth => const Color(0xFF8D6E63),
        ElementType.wind => const Color(0xFF00ACC1),
        ElementType.lightning => const Color(0xFFFDD835),
        ElementType.ice => const Color(0xFF80DEEA),
        ElementType.light => const Color(0xFFFFEE58),
        ElementType.dark => const Color(0xFF8E24AA),
        ElementType.nature => const Color(0xFF43A047),
        ElementType.shadow => const Color(0xFF7E57C2),
      };
}
