import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/character.dart';
import '../../providers/app_state.dart';

class ItemsTab extends StatelessWidget {
  const ItemsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final accentColor = state.accentColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = state.character.items;

    return Stack(
      children: [
        items.isEmpty
            ? const Center(child: Text('Inventory is empty.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                itemCount: items.length,
                itemBuilder: (context, i) => _ItemCard(
                  item: items[i],
                  index: i,
                  accentColor: accentColor,
                  isDark: isDark,
                ),
              ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            backgroundColor: accentColor,
            foregroundColor: Colors.white,
            onPressed: () => _showItemForm(context, state),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  void _showItemForm(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemFormSheet(state: state),
    );
  }
}

// ─── Item card ────────────────────────────────────────────────────────────────

class _ItemCard extends StatelessWidget {
  final CharacterItem item;
  final int index;
  final Color accentColor;
  final bool isDark;

  const _ItemCard({
    required this.item,
    required this.index,
    required this.accentColor,
    required this.isDark,
  });

  Color get _rarityColor => switch (item.rarity.toLowerCase()) {
        'uncommon' => const Color(0xFF66BB6A),
        'rare' => const Color(0xFF42A5F5),
        'legendary' => const Color(0xFFFF7043),
        _ => Colors.grey,
      };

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
            // Header row
            Row(
              children: [
                Text(item.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                // Qty controls
                _QtyControl(
                  qty: item.quantity,
                  onDecrement: () => state.adjustItemQty(index, -1),
                  onIncrement: () => state.adjustItemQty(index, 1),
                  accentColor: accentColor,
                ),
              ],
            ),
            // Description
            if (item.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                item.description,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.55)
                      : Colors.black.withValues(alpha: 0.5),
                ),
              ),
            ],
            const SizedBox(height: 8),
            // Tags row
            Row(
              children: [
                _tag('⚖ ${item.weightValue}kg', Colors.blueGrey),
                const SizedBox(width: 6),
                _tag(item.rarity, _rarityColor),
                if (item.healthChange != 0) ...[
                  const SizedBox(width: 6),
                  _tag(
                    '${item.healthChange > 0 ? '+' : ''}${item.healthChange} HP',
                    item.healthChange > 0 ? Colors.green : Colors.red,
                  ),
                ],
                if (item.sanityChange != 0) ...[
                  const SizedBox(width: 6),
                  _tag(
                    '${item.sanityChange > 0 ? '+' : ''}${item.sanityChange} SAN',
                    item.sanityChange > 0 ? Colors.blue : Colors.orange,
                  ),
                ],
                const Spacer(),
                // Use button
                if (item.healthChange != 0 || item.sanityChange != 0)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => state.useItem(index),
                    icon: const Icon(Icons.play_arrow_rounded, size: 14),
                    label: const Text('Use', style: TextStyle(fontSize: 12)),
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
                    builder: (_) => _ItemFormSheet(
                      state: context.read<AppState>(),
                      editIndex: index,
                      initial: item,
                    ),
                  ),
                ),
                // Delete
                IconButton(
                  icon: Icon(Icons.delete_outline,
                      size: 16, color: Colors.red[300]),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: () => state.removeItem(index),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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

// ─── Quantity control ─────────────────────────────────────────────────────────

class _QtyControl extends StatelessWidget {
  final int qty;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final Color accentColor;

  const _QtyControl({
    required this.qty,
    required this.onDecrement,
    required this.onIncrement,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _iconBtn(Icons.remove, onDecrement, accentColor),
        SizedBox(
          width: 28,
          child: Text(
            '$qty',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: accentColor,
            ),
          ),
        ),
        _iconBtn(Icons.add, onIncrement, accentColor),
      ],
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap, Color color) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 16, color: color),
        ),
      );
}

// ─── Item form sheet ──────────────────────────────────────────────────────────

class _ItemFormSheet extends StatefulWidget {
  final AppState state;
  final int? editIndex;
  final CharacterItem? initial;

  const _ItemFormSheet({required this.state, this.editIndex, this.initial});

  @override
  State<_ItemFormSheet> createState() => _ItemFormSheetState();
}

class _ItemFormSheetState extends State<_ItemFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _emoji;
  late final TextEditingController _weight;
  late final TextEditingController _qty;
  late final TextEditingController _hpChange;
  late final TextEditingController _sanChange;
  String _rarity = 'Common';

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _name = TextEditingController(text: i?.name ?? '');
    _desc = TextEditingController(text: i?.description ?? '');
    _emoji = TextEditingController(text: i?.emoji ?? '📦');
    _weight = TextEditingController(text: i?.weightValue.toString() ?? '1.0');
    _qty = TextEditingController(text: i?.quantity.toString() ?? '1');
    _hpChange = TextEditingController(text: i?.healthChange.toString() ?? '0');
    _sanChange =
        TextEditingController(text: i?.sanityChange.toString() ?? '0');
    _rarity = i?.rarity ?? 'Common';
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _emoji, _weight, _qty, _hpChange, _sanChange]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final item = CharacterItem(
      name: _name.text.trim(),
      description: _desc.text.trim(),
      emoji: _emoji.text.trim().isEmpty ? '📦' : _emoji.text.trim(),
      weightValue: double.tryParse(_weight.text) ?? 1.0,
      quantity: int.tryParse(_qty.text) ?? 1,
      rarity: _rarity,
      healthChange: int.tryParse(_hpChange.text) ?? 0,
      sanityChange: int.tryParse(_sanChange.text) ?? 0,
    );
    if (widget.editIndex != null) {
      widget.state.updateItem(widget.editIndex!, item);
    } else {
      widget.state.addItem(item);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = widget.state.accentColor;
    final isEdit = widget.editIndex != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
                  isEdit ? 'EDIT ITEM' : 'NEW ITEM',
                  style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                      color: accentColor),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    SizedBox(
                      width: 64,
                      child: TextFormField(
                        controller: _emoji,
                        decoration:
                            const InputDecoration(labelText: 'Icon', border: OutlineInputBorder()),
                        style: const TextStyle(fontSize: 22),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                            labelText: 'Name *', border: OutlineInputBorder()),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  decoration: const InputDecoration(
                      labelText: 'Description', border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _weight,
                        decoration: const InputDecoration(
                            labelText: 'Weight (kg)',
                            border: OutlineInputBorder()),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _qty,
                        decoration: const InputDecoration(
                            labelText: 'Amount',
                            border: OutlineInputBorder()),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Rarity dropdown
                DropdownButtonFormField<String>(
                  initialValue: _rarity,
                  decoration: const InputDecoration(
                      labelText: 'Rarity', border: OutlineInputBorder()),
                  items: ['Common', 'Uncommon', 'Rare', 'Legendary']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setState(() => _rarity = v ?? 'Common'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _hpChange,
                        decoration: const InputDecoration(
                            labelText: 'HP change',
                            hintText: '+30 or -10',
                            border: OutlineInputBorder()),
                        keyboardType: const TextInputType.numberWithOptions(signed: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _sanChange,
                        decoration: const InputDecoration(
                            labelText: 'Sanity change',
                            hintText: '+15 or -5',
                            border: OutlineInputBorder()),
                        keyboardType: const TextInputType.numberWithOptions(signed: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: accentColor),
                    onPressed: _submit,
                    child: Text(isEdit ? 'Save Changes' : 'Add Item'),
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
