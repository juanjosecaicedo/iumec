import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../providers/registration_provider.dart';
import 'registration_form_controller.dart';
import 'registration_form_footer.dart';
import 'registration_step_contact.dart';
import 'registration_step_faith.dart';
import 'registration_step_indicator.dart';
import 'registration_step_personal.dart';

class RegistrationFormCard extends StatelessWidget {
  final RegistrationFormController ctrl;
  final RegistrationProvider provider;
  final bool isWide;
  final VoidCallback onChanged;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  const RegistrationFormCard({
    super.key,
    required this.ctrl,
    required this.provider,
    required this.isWide,
    required this.onChanged,
    required this.onPrev,
    required this.onNext,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          LuminaFaithDesignSystem.getCardPadding(context),
        ),
        child: Form(
          key: ctrl.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RegistrationStepIndicator(currentStep: ctrl.currentStep),
              if (ctrl.currentStep == 0)
                RegistrationStepPersonal(
                  ctrl: ctrl,
                  isWide: isWide,
                  onChanged: onChanged,
                )
              else if (ctrl.currentStep == 1)
                RegistrationStepContact(ctrl: ctrl, onChanged: onChanged)
              else
                RegistrationStepFaith(ctrl: ctrl, onChanged: onChanged),
              const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
              RegistrationFormFooter(
                provider: provider,
                currentStep: ctrl.currentStep,
                onPrev: onPrev,
                onNext: onNext,
                onSubmit: onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
