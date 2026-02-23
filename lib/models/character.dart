import 'element_type.dart';

// ─── Weapon type enum ────────────────────────────────────────────────────────

enum WeaponType {
  sword,
  dagger,
  bow,
  crossbow,
  staff,
  axe,
  spear,
  mace,
  hammer,
  unarmed,
}

extension WeaponTypeX on WeaponType {
  String get label => switch (this) {
        WeaponType.sword => 'Sword',
        WeaponType.dagger => 'Dagger',
        WeaponType.bow => 'Bow',
        WeaponType.crossbow => 'Crossbow',
        WeaponType.staff => 'Staff',
        WeaponType.axe => 'Axe',
        WeaponType.spear => 'Spear',
        WeaponType.mace => 'Mace',
        WeaponType.hammer => 'Hammer',
        WeaponType.unarmed => 'Unarmed',
      };

  String get emoji => switch (this) {
        WeaponType.sword => '⚔️',
        WeaponType.dagger => '🗡️',
        WeaponType.bow => '🏹',
        WeaponType.crossbow => '🏹',
        WeaponType.staff => '🪄',
        WeaponType.axe => '🪓',
        WeaponType.spear => '🔱',
        WeaponType.mace => '🔨',
        WeaponType.hammer => '🔨',
        WeaponType.unarmed => '👊',
      };

  static WeaponType fromString(String s) => WeaponType.values
      .firstWhere((e) => e.name == s, orElse: () => WeaponType.sword);
}

// ─── Character ───────────────────────────────────────────────────────────────

class Character {
  String name;
  String? imagePath;
  List<ElementType> affinities;
  int currentHealth;
  int maxHealth;
  int currentSanity;
  int maxSanity;
  int intelligence;
  int clarity;
  int physical;
  int charisma;
  int psique;
  List<CharacterItem> items;
  List<MagicSpell> magicSpells;
  List<Weapon> weapons;

  Character({
    required this.name,
    this.imagePath,
    required this.affinities,
    required this.currentHealth,
    required this.maxHealth,
    required this.currentSanity,
    required this.maxSanity,
    required this.intelligence,
    required this.clarity,
    required this.physical,
    required this.charisma,
    required this.psique,
    required this.items,
    required this.magicSpells,
    required this.weapons,
  });

  factory Character.sample() => Character(
        name: 'Lyra Ashveil',
        affinities: [ElementType.fire, ElementType.shadow],
        currentHealth: 75,
        maxHealth: 100,
        currentSanity: 60,
        maxSanity: 80,
        intelligence: 3,
        clarity: 4,
        physical: 2,
        charisma: 4,
        psique: 3,
        items: [
          CharacterItem(
            name: 'Health Potion',
            description: 'Restores HP instantly upon consumption.',
            quantity: 3,
            emoji: '🧪',
            weightValue: 0.5,
            rarity: 'Common',
            healthChange: 30,
            sanityChange: 0,
          ),
          CharacterItem(
            name: 'Calming Herb',
            description: 'Soothes the mind, restoring sanity.',
            quantity: 2,
            emoji: '🌿',
            weightValue: 0.2,
            rarity: 'Uncommon',
            healthChange: 0,
            sanityChange: 15,
          ),
          CharacterItem(
            name: 'Iron Ration',
            description: 'Sustenance for one full day of travel.',
            quantity: 5,
            emoji: '🍖',
            weightValue: 1.0,
            rarity: 'Common',
            healthChange: 5,
            sanityChange: 0,
          ),
        ],
        magicSpells: [
          MagicSpell(
            name: 'Fireball',
            description: 'Launches a ball of flame at a target area.',
            element: ElementType.fire,
            range: '30m',
            sanityDrain: 5,
            healthDrain: 0,
            damageDice: '2d6',
          ),
          MagicSpell(
            name: 'Ember Shield',
            description: 'Wraps the caster in a shell of glowing embers.',
            element: ElementType.fire,
            range: 'Self',
            sanityDrain: 10,
            healthDrain: 0,
            damageDice: null,
          ),
          MagicSpell(
            name: 'Shadow Veil',
            description: 'Cloaks the caster in darkness.',
            element: ElementType.shadow,
            range: 'Self',
            sanityDrain: 8,
            healthDrain: 3,
            damageDice: null,
          ),
        ],
        weapons: [
          Weapon(
            name: 'Enchanted Shortsword',
            description: 'An ancient blade infused with arcane fire.',
            weaponType: WeaponType.sword,
            damageDice: '1d6+2',
          ),
          Weapon(
            name: 'Flame Bow',
            description: 'Arrows ignite on impact.',
            weaponType: WeaponType.bow,
            damageDice: '1d8+1',
          ),
        ],
      );

  // ─── JSON ──────────────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'name': name,
        'imagePath': imagePath,
        'affinities': affinities.map((e) => e.name).toList(),
        'currentHealth': currentHealth,
        'maxHealth': maxHealth,
        'currentSanity': currentSanity,
        'maxSanity': maxSanity,
        'intelligence': intelligence,
        'clarity': clarity,
        'physical': physical,
        'charisma': charisma,
        'psique': psique,
        'items': items.map((e) => e.toJson()).toList(),
        'magicSpells': magicSpells.map((e) => e.toJson()).toList(),
        'weapons': weapons.map((e) => e.toJson()).toList(),
      };

  factory Character.fromJson(Map<String, dynamic> j) => Character(
        name: j['name'] as String? ?? 'Unknown',
        imagePath: j['imagePath'] as String?,
        affinities: (j['affinities'] as List<dynamic>? ?? [])
            .map((e) => ElementType.values
                .firstWhere((el) => el.name == e,
                    orElse: () => ElementType.fire))
            .toList(),
        currentHealth: j['currentHealth'] as int? ?? 100,
        maxHealth: j['maxHealth'] as int? ?? 100,
        currentSanity: j['currentSanity'] as int? ?? 80,
        maxSanity: j['maxSanity'] as int? ?? 80,
        intelligence: j['intelligence'] as int? ?? 1,
        clarity: j['clarity'] as int? ?? 1,
        physical: j['physical'] as int? ?? 1,
        charisma: j['charisma'] as int? ?? 1,
        psique: j['psique'] as int? ?? 1,
        items: (j['items'] as List<dynamic>? ?? [])
            .map((e) => CharacterItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        magicSpells: (j['magicSpells'] as List<dynamic>? ?? [])
            .map((e) => MagicSpell.fromJson(e as Map<String, dynamic>))
            .toList(),
        weapons: (j['weapons'] as List<dynamic>? ?? [])
            .map((e) => Weapon.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

// ─── CharacterItem ───────────────────────────────────────────────────────────

class CharacterItem {
  String name;
  String description;
  int quantity;
  String emoji;
  double weightValue; // in kg
  String rarity;
  int healthChange; // positive = heal, negative = damage on use
  int sanityChange; // positive = restore, negative = drain on use

  CharacterItem({
    required this.name,
    required this.description,
    required this.quantity,
    required this.emoji,
    required this.weightValue,
    required this.rarity,
    required this.healthChange,
    required this.sanityChange,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'quantity': quantity,
        'emoji': emoji,
        'weightValue': weightValue,
        'rarity': rarity,
        'healthChange': healthChange,
        'sanityChange': sanityChange,
      };

  factory CharacterItem.fromJson(Map<String, dynamic> j) => CharacterItem(
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        quantity: j['quantity'] as int? ?? 1,
        emoji: j['emoji'] as String? ?? '📦',
        weightValue: (j['weightValue'] as num?)?.toDouble() ?? 1.0,
        rarity: j['rarity'] as String? ?? 'Common',
        healthChange: j['healthChange'] as int? ?? 0,
        sanityChange: j['sanityChange'] as int? ?? 0,
      );
}

// ─── MagicSpell ──────────────────────────────────────────────────────────────

class MagicSpell {
  String name;
  String description;
  ElementType element;
  String range;
  int sanityDrain; // sanity cost to cast
  int healthDrain; // health cost to cast (blood magic)
  String? damageDice; // e.g. "2d6", null if no damage roll

  MagicSpell({
    required this.name,
    required this.description,
    required this.element,
    required this.range,
    required this.sanityDrain,
    required this.healthDrain,
    this.damageDice,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'element': element.name,
        'range': range,
        'sanityDrain': sanityDrain,
        'healthDrain': healthDrain,
        'damageDice': damageDice,
      };

  factory MagicSpell.fromJson(Map<String, dynamic> j) => MagicSpell(
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        element: ElementType.values.firstWhere(
            (e) => e.name == j['element'],
            orElse: () => ElementType.fire),
        range: j['range'] as String? ?? '-',
        sanityDrain: j['sanityDrain'] as int? ?? 0,
        healthDrain: j['healthDrain'] as int? ?? 0,
        damageDice: j['damageDice'] as String?,
      );
}

// ─── Weapon ──────────────────────────────────────────────────────────────────

class Weapon {
  String name;
  String description;
  WeaponType weaponType;
  String damageDice; // e.g. "1d6+2"

  Weapon({
    required this.name,
    required this.description,
    required this.weaponType,
    required this.damageDice,
  });

  String get emoji => weaponType.emoji;

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'weaponType': weaponType.name,
        'damageDice': damageDice,
      };

  factory Weapon.fromJson(Map<String, dynamic> j) => Weapon(
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        weaponType:
            WeaponTypeX.fromString(j['weaponType'] as String? ?? 'sword'),
        damageDice: j['damageDice'] as String? ?? '1d6',
      );
}
