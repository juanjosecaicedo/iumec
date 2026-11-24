import 'package:material_ui/material_ui.dart';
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
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: value,
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: Theme.of(context).colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
