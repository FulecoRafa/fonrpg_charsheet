import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/character.dart';
import '../models/element_type.dart';
import '../providers/app_state.dart';

class CharacterAvatarSection extends StatelessWidget {
  final Character character;

  const CharacterAvatarSection({super.key, required this.character});

  @override
  Widget build(BuildContext context) {
    final accentColor = context.watch<AppState>().accentColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: _TappableAvatar(
            imagePath: character.imagePath,
            accentColor: accentColor,
            isDark: isDark,
          ),
        ),
        const SizedBox(height: 5),
        _TappableName(name: character.name, accentColor: accentColor),
        const SizedBox(height: 5),
        _AffinityBadges(affinities: character.affinities, isDark: isDark),
      ],
    );
  }
}

// ─── Tappable avatar ──────────────────────────────────────────────────────────

class _TappableAvatar extends StatelessWidget {
  final String? imagePath;
  final Color accentColor;
  final bool isDark;

  const _TappableAvatar({
    this.imagePath,
    required this.accentColor,
    required this.isDark,
  });

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (picked != null && context.mounted) {
      context.read<AppState>().setImagePath(picked.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pickImage(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = (constraints.maxWidth * 0.78).clamp(40.0, 100.0);
          return Stack(
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accentColor.withValues(alpha: isDark ? 0.35 : 0.2),
                      accentColor.withValues(alpha: isDark ? 0.1 : 0.05),
                    ],
                  ),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.65),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: isDark ? 0.3 : 0.15),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: imagePath != null
                    ? ClipOval(
                        child: Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _placeholder(size, accentColor),
                        ),
                      )
                    : _placeholder(size, accentColor),
              ),
              // Camera edit indicator
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor,
                    border: Border.all(
                      color: isDark ? const Color(0xFF0C0C14) : Colors.white,
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(Icons.camera_alt, size: 11, color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _placeholder(double size, Color color) => Center(
        child: Icon(
          Icons.person_outline_rounded,
          size: size * 0.48,
          color: color.withValues(alpha: 0.7),
        ),
      );
}

// ─── Tappable name ────────────────────────────────────────────────────────────

class _TappableName extends StatelessWidget {
  final String name;
  final Color accentColor;

  const _TappableName({required this.name, required this.accentColor});

  void _editName(BuildContext context) {
    final ctrl = TextEditingController(text: name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Character Name'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Enter name…'),
          onSubmitted: (_) => _submit(context, ctrl.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => _submit(context, ctrl.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _submit(BuildContext context, String value) {
    if (value.trim().isNotEmpty) {
      context.read<AppState>().setName(value);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => _editName(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 3),
          Icon(Icons.edit, size: 10, color: accentColor.withValues(alpha: 0.7)),
        ],
      ),
    );
  }
}

// ─── Affinity badges ──────────────────────────────────────────────────────────

class _AffinityBadges extends StatelessWidget {
  final List<ElementType> affinities;
  final bool isDark;

  const _AffinityBadges({required this.affinities, required this.isDark});

  void _editAffinities(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AffinityEditorSheet(current: affinities),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _editAffinities(context),
      child: Wrap(
        spacing: 4,
        alignment: WrapAlignment.center,
        children: [
          ...affinities.map((el) => Tooltip(
                message: el.label,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: el.accentColor.withValues(alpha: isDark ? 0.2 : 0.15),
                    border: Border.all(
                      color: el.accentColor.withValues(alpha: 0.6),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(el.emoji, style: const TextStyle(fontSize: 13)),
                  ),
                ),
              )),
          if (affinities.isEmpty)
            Icon(Icons.add_circle_outline, size: 22,
                color: Colors.grey.withValues(alpha: 0.6)),
        ],
      ),
    );
  }
}

// ─── Affinity editor sheet ───────────────────────────────────────────────────

class _AffinityEditorSheet extends StatefulWidget {
  final List<ElementType> current;

  const _AffinityEditorSheet({required this.current});

  @override
  State<_AffinityEditorSheet> createState() => _AffinityEditorSheetState();
}

class _AffinityEditorSheetState extends State<_AffinityEditorSheet> {
  late List<ElementType> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.current);
  }

  void _toggle(ElementType el) {
    setState(() {
      if (_selected.contains(el)) {
        _selected.remove(el);
      } else {
        _selected.add(el);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = context.read<AppState>();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF16162A) : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'ELEMENT AFFINITIES',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 3,
              fontWeight: FontWeight.bold,
              color: state.accentColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'First selected sets the accent color',
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: ElementType.values.map((el) {
              final sel = _selected.contains(el);
              return GestureDetector(
                onTap: () => _toggle(el),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: el.accentColor.withValues(alpha: sel ? 0.28 : 0.1),
                    border: Border.all(
                      color: el.accentColor.withValues(alpha: sel ? 0.9 : 0.3),
                      width: sel ? 2.5 : 1,
                    ),
                    boxShadow: sel
                        ? [
                            BoxShadow(
                              color: el.accentColor.withValues(alpha: 0.4),
                              blurRadius: 8,
                            )
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(el.emoji, style: const TextStyle(fontSize: 18)),
                      Text(
                        el.label,
                        style: TextStyle(
                          fontSize: 7,
                          color: el.accentColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    state.setAffinities(_selected);
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
