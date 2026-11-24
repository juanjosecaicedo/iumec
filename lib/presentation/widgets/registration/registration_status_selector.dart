import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import 'registration_labeled.dart';
import 'registration_options.dart';

/// Segmented control for the member status (Activo / Inactivo / Trasladado).
class RegistrationStatusSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const RegistrationStatusSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return RegistrationLabeled(
      label: context.tr('Estado del miembro'),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            for (final o in registrationMemberStatuses)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: o.value == value,
                  child: Material(
                    key: ValueKey('status_${o.value}'),
                    color: o.value == value ? cs.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => onChanged(o.value),
                      child: SizedBox(
                        height: 40,
                        child: Center(
                          child: Text(
                            context.tr(o.label),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: o.value == value
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: o.value == value ? cs.primary : cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
