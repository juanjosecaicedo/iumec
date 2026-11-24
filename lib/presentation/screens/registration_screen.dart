import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/registration_provider.dart';
import '../widgets/registration/registration_form_controller.dart';
import '../widgets/registration/registration_options.dart';
import '../widgets/registration/registration_params_builder.dart';
import '../widgets/registration/registration_step_flow.dart';
import '../widgets/registration/registration_step_meta.dart';
import '../widgets/registration/registration_success_view.dart';
import '../widgets/registration/registration_welcome_view.dart';
import '../../core/l10n/app_strings.dart';

/// Member registration onboarding: welcome → 7 short steps → success.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _ctrl = RegistrationFormController();
  bool _started = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _back() => setState(
    () => _ctrl.currentStep == 0 ? _started = false : _ctrl.currentStep--,
  );

  void _restart({required bool started}) {
    setState(() {
      _ctrl.reset();
      _started = started;
    });
    context.read<RegistrationProvider>().resetStatus();
  }

  void _close() => Navigator.of(context).canPop()
      ? Navigator.of(context).pop()
      : _restart(started: false);

  void _next() {
    FocusScope.of(context).unfocus();
    if (!(_ctrl.formKey.currentState?.validate() ?? false)) return;
    if (_ctrl.currentStep < registrationStepCount - 1) {
      setState(() => _ctrl.currentStep++);
      return;
    }
    context.read<RegistrationProvider>().submit(buildRegisterMemberParams(_ctrl));
  }

  Widget _content(RegistrationProvider provider) {
    if (provider.status == RegistrationStatus.success) {
      return RegistrationSuccessView(
        firstName: _ctrl.firstName.text.trim(),
        churchName: _ctrl.selectedChurchName ?? '',
        statusLabel: context.tr(
          registrationOptionLabel(registrationMemberStatuses, _ctrl.status),
        ),
        email: _ctrl.email.text.trim(),
        onHome: _close,
        onRegisterAnother: () => _restart(started: true),
      );
    }
    if (!_started) {
      return RegistrationWelcomeView(
        onStart: () => setState(() => _started = true),
        onClose: _close,
      );
    }
    return RegistrationStepFlow(
      ctrl: _ctrl,
      provider: provider,
      onBack: _back,
      onClose: _close,
      onNext: _next,
      onChanged: () => setState(() {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RegistrationProvider>();
    final inSteps = _started && provider.status != RegistrationStatus.success;

    return PopScope(
      canPop: !inSteps,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(body: SafeArea(child: _content(provider))),
    );
  }
}
