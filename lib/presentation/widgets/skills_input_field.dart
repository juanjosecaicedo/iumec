import 'package:material_ui/material_ui.dart';
import '../../design_system.dart';

import '../../core/l10n/app_strings.dart';
class SkillsInputField extends StatefulWidget {
  final List<String> skills;
  final ValueChanged<List<String>> onChanged;
  final TextEditingController? controller;

  const SkillsInputField({
    super.key,
    required this.skills,
    required this.onChanged,
    this.controller,
  });

  @override
  State<SkillsInputField> createState() => _SkillsInputFieldState();
}

class _SkillsInputFieldState extends State<SkillsInputField> {
  late final TextEditingController _internalCtrl;
  final FocusNode _focusNode = FocusNode();

  TextEditingController get _ctrl => widget.controller ?? _internalCtrl;

  @override
  void initState() {
    super.initState();
    _internalCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _internalCtrl.dispose();
    super.dispose();
  }

  void _addSkill(String raw) {
    final parts = raw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      _ctrl.clear();
      return;
    }

    final updated = List<String>.from(widget.skills);
    var changed = false;

    for (final skill in parts) {
      final exists = updated.any(
        (existing) => existing.toLowerCase() == skill.toLowerCase(),
      );
      if (!exists) {
        updated.add(skill);
        changed = true;
      }
    }

    _ctrl.clear();
    if (changed) {
      widget.onChanged(updated);
    }
    _focusNode.requestFocus();
  }

  void _removeSkill(String skill) {
    final updated = List<String>.from(widget.skills)..remove(skill);
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          key: const ValueKey('field_skills_input'),
          controller: _ctrl,
          focusNode: _focusNode,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: _addSkill,
          onChanged: (value) {
            if (value.contains(',')) {
              _addSkill(value);
            }
          },
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            label: context.tr('Habilidades / Dones (Skills)'),
            hint: 'Ej: Guitarra, Canto, Diseño (presiona Enter)',
            icon: Icons.auto_awesome_outlined,
            suffixIcon: IconButton(
              key: const ValueKey('btn_add_skill'),
              tooltip: context.tr('Agregar habilidad'),
              icon: const Icon(
                Icons.add_circle_outline,
                color: LuminaFaithDesignSystem.primary,
              ),
              onPressed: () => _addSkill(_ctrl.text),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.skills.isEmpty
              ? 'Escribe una habilidad y presiona Enter para agregarla.'
              : '${widget.skills.length} ${widget.skills.length == 1 ? "habilidad agregada" : "habilidades agregadas"}',
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (widget.skills.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.skills.map((skill) {
              return Chip(
                label: Text(
                  skill,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: LuminaFaithDesignSystem.primary,
                  ),
                ),
                backgroundColor: const Color(0xFFE8F5E9),
                side: BorderSide(
                  color: LuminaFaithDesignSystem.primaryContainer.withValues(
                    alpha: 0.4,
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                deleteIcon: const Icon(
                  Icons.close,
                  size: 16,
                  color: LuminaFaithDesignSystem.primary,
                ),
                deleteButtonTooltipMessage: 'Quitar $skill',
                onDeleted: () => _removeSkill(skill),
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
