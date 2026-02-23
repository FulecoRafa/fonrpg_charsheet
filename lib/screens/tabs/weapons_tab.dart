import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/character.dart';
import '../../providers/app_state.dart';
import '../../utils/dice_roller.dart';

class WeaponsTab extends StatelessWidget {
  const WeaponsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weapons = state.character.weapons;

    return Stack(
      children: [
        weapons.isEmpty
            ? const Center(child: Text('No weapons equipped.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                itemCount: weapons.length,
                itemBuilder: (context, i) => _WeaponCard(
                  weapon: weapons[i],
                  index: i,
                  accentColor: state.accentColor,
                  isDark: isDark,
                ),
              ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            backgroundColor: state.accentColor,
            foregroundColor: Colors.white,
            onPressed: () => _showWeaponForm(context, state),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  void _showWeaponForm(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WeaponFormSheet(state: state),
    );
  }
}

// ─── Weapon card ──────────────────────────────────────────────────────────────

class _WeaponCard extends StatelessWidget {
  final Weapon weapon;
  final int index;
  final Color accentColor;
  final bool isDark;

  const _WeaponCard({
    required this.weapon,
    required this.index,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Text(weapon.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weapon.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        weapon.weaponType.label,
                        style: TextStyle(
                          fontSize: 11,
                          color: accentColor.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                // Edit
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => _WeaponFormSheet(
                      state: context.read<AppState>(),
                      editIndex: index,
                      initial: weapon,
                    ),
                  ),
                ),
                // Delete
                IconButton(
                  icon: Icon(Icons.delete_outline,
                      size: 16, color: Colors.red[300]),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: () => state.removeWeapon(index),
                ),
              ],
            ),
            // Description
            if (weapon.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                weapon.description,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.55)
                      : Colors.black.withValues(alpha: 0.5),
                ),
              ),
            ],
            const SizedBox(height: 10),
            // Dice roll row
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                    border:
                        Border.all(color: Colors.red.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    weapon.damageDice,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[400]),
                  ),
                ),
                const SizedBox(width: 10),
                _DiceRollButton(
                  notation: weapon.damageDice,
                  accentColor: accentColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Animated dice roll button ────────────────────────────────────────────────

class _DiceRollButton extends StatefulWidget {
  final String notation;
  final Color accentColor;

  const _DiceRollButton({required this.notation, required this.accentColor});

  @override
  State<_DiceRollButton> createState() => _DiceRollButtonState();
}

class _DiceRollButtonState extends State<_DiceRollButton> {
  int? _result;
  bool _rolling = false;
  Timer? _timer;

  void _roll() {
    if (_rolling) return;
    setState(() {
      _rolling = true;
      _result = null;
    });

    int ticks = 0;
    final rng = Random();
    _timer = Timer.periodic(const Duration(milliseconds: 60), (t) {
      setState(() => _result = rng.nextInt(20) + 1);
      ticks++;
      if (ticks >= 14) {
        t.cancel();
        setState(() {
          _result = DiceRoller.roll(widget.notation);
          _rolling = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.accentColor;
    return InkWell(
      onTap: _roll,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎲', style: TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 80),
              child: Text(
                _result != null ? 'Roll: $_result' : 'Roll',
                key: ValueKey(_result),
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Weapon form sheet ────────────────────────────────────────────────────────

class _WeaponFormSheet extends StatefulWidget {
  final AppState state;
  final int? editIndex;
  final Weapon? initial;

  const _WeaponFormSheet({required this.state, this.editIndex, this.initial});

  @override
  State<_WeaponFormSheet> createState() => _WeaponFormSheetState();
}

class _WeaponFormSheetState extends State<_WeaponFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _damageDice;
  late WeaponType _type;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _name = TextEditingController(text: i?.name ?? '');
    _desc = TextEditingController(text: i?.description ?? '');
    _damageDice = TextEditingController(text: i?.damageDice ?? '1d6');
    _type = i?.weaponType ?? WeaponType.sword;
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _damageDice]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final weapon = Weapon(
      name: _name.text.trim(),
      description: _desc.text.trim(),
      weaponType: _type,
      damageDice: _damageDice.text.trim(),
    );
    if (widget.editIndex != null) {
      widget.state.updateWeapon(widget.editIndex!, weapon);
    } else {
      widget.state.addWeapon(weapon);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = widget.state.accentColor;
    final isEdit = widget.editIndex != null;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF16162A) : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? 'EDIT WEAPON' : 'NEW WEAPON',
                  style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                      color: accentColor),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                      labelText: 'Name *', border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  decoration: const InputDecoration(
                      labelText: 'Description', border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                // Weapon type selector
                const Text('Type', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: WeaponType.values.map((t) {
                    final sel = _type == t;
                    return GestureDetector(
                      onTap: () => setState(() => _type = t),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: accentColor
                              .withValues(alpha: sel ? 0.2 : 0.06),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accentColor
                                .withValues(alpha: sel ? 0.8 : 0.25),
                            width: sel ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(t.emoji,
                                style: const TextStyle(fontSize: 13)),
                            const SizedBox(width: 4),
                            Text(t.label,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: accentColor,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _damageDice,
                  decoration: const InputDecoration(
                      labelText: 'Damage dice (e.g. 1d6+2)',
                      border: OutlineInputBorder()),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    return DiceRoller.isValid(v.trim())
                        ? null
                        : 'Invalid format (e.g. 2d6+3)';
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: accentColor),
                    onPressed: _submit,
                    child: Text(isEdit ? 'Save Changes' : 'Add Weapon'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
