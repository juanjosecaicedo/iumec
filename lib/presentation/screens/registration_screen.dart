import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/registration_provider.dart';
import '../widgets/gradient_header.dart';
import '../widgets/registration/registration_date_picker.dart';
import '../widgets/registration/registration_form_card.dart';
import '../widgets/registration/registration_form_controller.dart';
import '../widgets/registration/registration_params_builder.dart';
import '../widgets/registration/registration_success_card.dart';

import '../../core/l10n/app_strings.dart';
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _ctrl = RegistrationFormController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (!(_ctrl.formKey.currentState?.validate() ?? false)) return;
    if (_ctrl.currentStep == 1 && _ctrl.selectedChurchId == null) {
      return showRegistrationChurchPrompt(context);
    }
    if (_ctrl.currentStep < 2) setState(() => _ctrl.currentStep++);
  }

  void _submit() {
    if (!_ctrl.formKey.currentState!.validate()) return;
    if (_ctrl.selectedChurchId == null) {
      setState(() => _ctrl.currentStep = 1);
      return showRegistrationChurchPrompt(context);
    }
    context.read<RegistrationProvider>().submit(
      buildRegisterMemberParams(_ctrl),
    );
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final provider = context.watch<RegistrationProvider>();
    final isWide = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GradientHeader(
              title: context.tr('Únete a la Comunidad'),
              subtitle: context.tr(
                'Regístrate oficialmente como miembro de IUMEC para recibir acompañamiento pastoral, invitaciones a eventos y vincularte a una sede.',
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: provider.status == RegistrationStatus.success
                    ? RegistrationSuccessCard(
                        fullName:
                            '${_ctrl.firstName.text.trim()} ${_ctrl.lastName.text.trim()}',
                        email: _ctrl.email.text.trim(),
                        onReset: () {
                          setState(_ctrl.reset);
                          context.read<RegistrationProvider>().resetStatus();
                        },
                      )
                    : RegistrationFormCard(
                        ctrl: _ctrl,
                        provider: provider,
                        isWide: isWide,
                        onChanged: () => setState(() {}),
                        onPrev: () => setState(() => _ctrl.currentStep--),
                        onNext: _nextStep,
                        onSubmit: _submit,
                      ),
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
          ],
        ),
      ),
    );
  }
}
