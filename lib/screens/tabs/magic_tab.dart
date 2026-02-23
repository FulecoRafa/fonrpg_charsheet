import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/character.dart';
import '../../models/element_type.dart';
import '../../providers/app_state.dart';
import '../../utils/dice_roller.dart';

class MagicTab extends StatelessWidget {
  const MagicTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spells = state.character.magicSpells;

    return Stack(
      children: [
        spells.isEmpty
            ? const Center(child: Text('No spells known.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                itemCount: spells.length,
                itemBuilder: (context, i) => _SpellCard(
                  spell: spells[i],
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
            onPressed: () => _showSpellForm(context, state),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  void _showSpellForm(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SpellFormSheet(state: state),
    );
  }
}

// ─── Spell card ───────────────────────────────────────────────────────────────

class _SpellCard extends StatelessWidget {
  final MagicSpell spell;
  final int index;
  final Color accentColor;
  final bool isDark;

  const _SpellCard({
    required this.spell,
    required this.index,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final elColor = spell.element.accentColor;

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
                Text(spell.element.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    spell.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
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
                    builder: (_) => _SpellFormSheet(
                      state: context.read<AppState>(),
                      editIndex: index,
                      initial: spell,
                    ),
                  ),
                ),
                // Delete
                IconButton(
                  icon: Icon(Icons.delete_outline,
                      size: 16, color: Colors.red[300]),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: () => state.removeSpell(index),
                ),
              ],
            ),
            // Description
            if (spell.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                spell.description,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.55)
                      : Colors.black.withValues(alpha: 0.5),
                ),
              ),
            ],
            const SizedBox(height: 8),
            // Tags
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _tag(spell.element.label, elColor),
                _tag('📍 ${spell.range}', Colors.purple),
                if (spell.sanityDrain > 0)
                  _tag('-${spell.sanityDrain} SAN', Colors.blue),
                if (spell.healthDrain > 0)
                  _tag('-${spell.healthDrain} HP', Colors.red),
                if (spell.damageDice != null)
                  _tag('🎲 ${spell.damageDice}', Colors.orange),
              ],
            ),
            const SizedBox(height: 10),
            // Action buttons
            Row(
              children: [
                // Cast button
                _ActionButton(
                  label: 'Cast',
                  icon: Icons.auto_fix_high,
                  color: elColor,
                  onTap: () => _castSpell(context, state),
                ),
                if (spell.damageDice != null) ...[
                  const SizedBox(width: 8),
                  _DiceRollButton(
                    notation: spell.damageDice!,
                    accentColor: accentColor,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _castSpell(BuildContext context, AppState state) {
    final char = state.character;
    final canCast = char.currentSanity >= spell.sanityDrain &&
        char.currentHealth >= spell.healthDrain;

    if (!canCast) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not enough HP or Sanity to cast this spell!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    state.castSpell(index);

    final parts = <String>[];
    if (spell.sanityDrain > 0) parts.add('-${spell.sanityDrain} SAN');
    if (spell.healthDrain > 0) parts.add('-${spell.healthDrain} HP');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${spell.name} cast! ${parts.join(', ')}'),
          backgroundColor: spell.element.accentColor.withValues(alpha: 0.85),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _tag(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 0.5),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 9, color: color, fontWeight: FontWeight.w500)),
      );
}

// ─── Action button ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// ─── Dice roll button + animated result ──────────────────────────────────────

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
    return InkWell(
      onTap: _roll,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _rolling ? '🎲' : (_result != null ? '🎲' : '🎲'),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(width: 5),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 80),
              child: Text(
                _result != null ? '$_result' : widget.notation,
                key: ValueKey(_result),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange[700],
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

// ─── Spell form sheet ─────────────────────────────────────────────────────────

class _SpellFormSheet extends StatefulWidget {
  final AppState state;
  final int? editIndex;
  final MagicSpell? initial;

  const _SpellFormSheet({required this.state, this.editIndex, this.initial});

  @override
  State<_SpellFormSheet> createState() => _SpellFormSheetState();
}

class _SpellFormSheetState extends State<_SpellFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _range;
  late final TextEditingController _sanDrain;
  late final TextEditingController _hpDrain;
  late final TextEditingController _damageDice;
  late ElementType _element;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _name = TextEditingController(text: i?.name ?? '');
    _desc = TextEditingController(text: i?.description ?? '');
    _range = TextEditingController(text: i?.range ?? '');
    _sanDrain = TextEditingController(text: i?.sanityDrain.toString() ?? '0');
    _hpDrain = TextEditingController(text: i?.healthDrain.toString() ?? '0');
    _damageDice = TextEditingController(text: i?.damageDice ?? '');
    _element = i?.element ?? ElementType.fire;
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _range, _sanDrain, _hpDrain, _damageDice]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final dice = _damageDice.text.trim();
    final spell = MagicSpell(
      name: _name.text.trim(),
      description: _desc.text.trim(),
      element: _element,
      range: _range.text.trim(),
      sanityDrain: int.tryParse(_sanDrain.text) ?? 0,
      healthDrain: int.tryParse(_hpDrain.text) ?? 0,
      damageDice: dice.isEmpty ? null : dice,
    );
    if (widget.editIndex != null) {
      widget.state.updateSpell(widget.editIndex!, spell);
    } else {
      widget.state.addSpell(spell);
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
                  isEdit ? 'EDIT SPELL' : 'NEW SPELL',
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
                // Element selector
                const Text('Element', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 6),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ElementType.values.map((el) {
                      final sel = _element == el;
                      return GestureDetector(
                        onTap: () => setState(() => _element = el),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: el.accentColor
                                .withValues(alpha: sel ? 0.25 : 0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: el.accentColor
                                  .withValues(alpha: sel ? 0.8 : 0.3),
                              width: sel ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(el.emoji,
                                  style: const TextStyle(fontSize: 14)),
                              const SizedBox(width: 4),
                              Text(el.label,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: el.accentColor,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _range,
                  decoration: const InputDecoration(
                      labelText: 'Range (e.g. 30m, Self)',
                      border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _sanDrain,
                        decoration: const InputDecoration(
                            labelText: 'Sanity cost',
                            border: OutlineInputBorder()),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _hpDrain,
                        decoration: const InputDecoration(
                            labelText: 'HP cost',
                            border: OutlineInputBorder()),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _damageDice,
                  decoration: const InputDecoration(
                      labelText: 'Damage dice (e.g. 2d6, leave blank if none)',
                      border: OutlineInputBorder()),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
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
                    child: Text(isEdit ? 'Save Changes' : 'Add Spell'),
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
