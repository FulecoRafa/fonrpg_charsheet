import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/character.dart';
import '../models/element_type.dart';

class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  Character _character = Character.sample();

  ThemeMode get themeMode => _themeMode;
  Character get character => _character;

  /// Accent color is always driven by the character's primary element affinity.
  Color get accentColor => _character.affinities.isNotEmpty
      ? _character.affinities.first.accentColor
      : const Color(0xFFE53935);

  AppState() {
    _loadFromJson();
  }

  // ─── Theme ────────────────────────────────────────────────────────────────

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  // ─── Character identity ───────────────────────────────────────────────────

  void setName(String name) {
    _character.name = name.trim();
    _save();
  }

  void setImagePath(String? path) {
    _character.imagePath = path;
    _save();
  }

  void setAffinities(List<ElementType> elements) {
    _character.affinities = elements;
    _save();
  }

  // ─── Stats ────────────────────────────────────────────────────────────────

  void modifyHealth(int delta) {
    _character.currentHealth =
        (_character.currentHealth + delta).clamp(0, _character.maxHealth);
    _save();
  }

  void modifySanity(int delta) {
    _character.currentSanity =
        (_character.currentSanity + delta).clamp(0, _character.maxSanity);
    _save();
  }

  // ─── Items ────────────────────────────────────────────────────────────────

  void addItem(CharacterItem item) {
    _character.items.add(item);
    _save();
  }

  void updateItem(int index, CharacterItem item) {
    _character.items[index] = item;
    _save();
  }

  void removeItem(int index) {
    _character.items.removeAt(index);
    _save();
  }

  void adjustItemQty(int index, int delta) {
    final item = _character.items[index];
    final newQty = item.quantity + delta;
    if (newQty <= 0) {
      _character.items.removeAt(index);
    } else {
      item.quantity = newQty;
    }
    _save();
  }

  /// Uses one item from [index], applying its health/sanity effects.
  void useItem(int index) {
    final item = _character.items[index];
    _character.currentHealth =
        (_character.currentHealth + item.healthChange).clamp(0, _character.maxHealth);
    _character.currentSanity =
        (_character.currentSanity + item.sanityChange).clamp(0, _character.maxSanity);
    adjustItemQty(index, -1); // also calls _save
  }

  // ─── Magic spells ─────────────────────────────────────────────────────────

  void addSpell(MagicSpell spell) {
    _character.magicSpells.add(spell);
    _save();
  }

  void updateSpell(int index, MagicSpell spell) {
    _character.magicSpells[index] = spell;
    _save();
  }

  void removeSpell(int index) {
    _character.magicSpells.removeAt(index);
    _save();
  }

  /// Casts the spell at [index] — drains HP and Sanity from the character.
  void castSpell(int index) {
    final spell = _character.magicSpells[index];
    _character.currentHealth =
        (_character.currentHealth - spell.healthDrain).clamp(0, _character.maxHealth);
    _character.currentSanity =
        (_character.currentSanity - spell.sanityDrain).clamp(0, _character.maxSanity);
    _save();
  }

  // ─── Weapons ──────────────────────────────────────────────────────────────

  void addWeapon(Weapon weapon) {
    _character.weapons.add(weapon);
    _save();
  }

  void updateWeapon(int index, Weapon weapon) {
    _character.weapons[index] = weapon;
    _save();
  }

  void removeWeapon(int index) {
    _character.weapons.removeAt(index);
    _save();
  }

  // ─── JSON persistence ─────────────────────────────────────────────────────

  Future<File> get _saveFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/fonrpg_character.json');
  }

  Future<void> _loadFromJson() async {
    try {
      final file = await _saveFile;
      if (await file.exists()) {
        final contents = await file.readAsString();
        final json = jsonDecode(contents) as Map<String, dynamic>;
        _character = Character.fromJson(json);
        notifyListeners();
      }
    } catch (_) {
      // Fall back to sample character on any parse/IO error
    }
  }

  void _save() {
    notifyListeners();
    _saveToJson();
  }

  Future<void> _saveToJson() async {
    try {
      final file = await _saveFile;
      await file.writeAsString(jsonEncode(_character.toJson()));
    } catch (_) {
      // Silently ignore on unsupported platforms during dev
    }
  }
}
