import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

class RegistrationSectionHeader extends StatelessWidget {
  final String label;
  const RegistrationSectionHeader(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceXs),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium!.copyWith(
          color: LuminaFaithDesignSystem.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class RegistrationResponsiveRow extends StatelessWidget {
  final bool isWide;
  final List<Widget> children;

  const RegistrationResponsiveRow({
    super.key,
    required this.isWide,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            Expanded(child: children[i]),
            if (i < children.length - 1) const SizedBox(width: 8),
          ],
        ],
      );
    }
    return Column(
      children: children
          .map(
            (c) => Padding(padding: const EdgeInsets.only(bottom: 8), child: c),
          )
          .toList(),
    );
  }
}

class RegistrationDateField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final VoidCallback onTap;
  final FormFieldValidator<String>? validator;

  const RegistrationDateField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    required this.onTap,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      autovalidateMode: validator != null
          ? AutovalidateMode.onUserInteraction
          : null,
      validator: validator,
      decoration: LuminaFaithDesignSystem.fieldDecoration(
        label: label,
        icon: icon,
        suffixIcon: const Icon(Icons.calendar_month_outlined),
      ),
    );
  }
}
