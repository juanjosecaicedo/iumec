import 'package:flutter/material.dart';
import '../../../design_system.dart';

class RegistrationFaithCheckbox extends StatelessWidget {
  final bool value;
  final String title;
  final ValueChanged<bool?> onChanged;

  const RegistrationFaithCheckbox({
    super.key,
    required this.value,
    required this.title,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LuminaFaithDesignSystem.surfaceContainerLow,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: value,
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: LuminaFaithDesignSystem.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
        ),
        title: Text(
          title,
          style: LuminaFaithDesignSystem.bodySm.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
