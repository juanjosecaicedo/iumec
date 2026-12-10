import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_strings.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/registration_provider.dart';
import 'registration_bottom_cta.dart';
import 'registration_form_controller.dart';
import 'registration_step_about.dart';
import 'registration_step_church.dart';
import 'registration_step_contact.dart';
import 'registration_step_faith.dart';
import 'registration_step_gifts.dart';
import 'registration_step_identity.dart';
import 'registration_step_meta.dart';
import 'registration_step_name.dart';
import 'registration_step_scaffold.dart';

/// Renders the current onboarding step with its header and bottom action.
class RegistrationStepFlow extends StatelessWidget {
  final RegistrationFormController ctrl;
  final RegistrationProvider provider;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final VoidCallback onNext;
  final VoidCallback onChanged;

  const RegistrationStepFlow({
    super.key,
    required this.ctrl,
    required this.provider,
    required this.onBack,
    required this.onClose,
    required this.onNext,
    required this.onChanged,
  });

  Widget _body(int step, bool requireBaptism) => switch (step) {
    0 => RegistrationStepName(ctrl: ctrl),
    1 => RegistrationStepIdentity(ctrl: ctrl, onChanged: onChanged),
    2 => RegistrationStepAbout(ctrl: ctrl, onChanged: onChanged),
    3 => RegistrationStepContact(ctrl: ctrl, onChanged: onChanged),
    4 => RegistrationStepChurch(ctrl: ctrl, onChanged: onChanged),
    5 => RegistrationStepFaith(
      ctrl: ctrl,
      onChanged: onChanged,
      requireBaptism: requireBaptism,
    ),
    _ => RegistrationStepGifts(ctrl: ctrl, onChanged: onChanged),
  };

  @override
  Widget build(BuildContext context) {
    final step = ctrl.currentStep;
    final isLast = step == registrationStepCount - 1;
    final hasError = provider.status == RegistrationStatus.error;
    final requireBaptism =
        context.watch<AppConfigProvider>().config?.membershipRequireBaptism ??
        false;

    return RegistrationStepScaffold(
      step: step,
      meta: registrationStepMetas(context)[step],
      formKey: ctrl.formKey,
      onBack: onBack,
      onClose: onClose,
      bottom: RegistrationBottomCta(
        label: isLast
            ? context.tr('Completar registro')
            : context.tr('Continuar'),
        icon: isLast ? Icons.check : Icons.arrow_forward,
        loading: provider.status == RegistrationStatus.loading,
        error: hasError
            ? context.tr(provider.errorMessage ?? 'Error desconocido')
            : null,
        note: isLast
            ? context.tr(
                'Al continuar aceptas el tratamiento de tus datos por IUMEC.',
              )
            : null,
        onPressed: onNext,
      ),
      child: _body(step, requireBaptism),
    );
  }
}
