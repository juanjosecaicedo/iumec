import 'package:material_ui/material_ui.dart';

import 'registration_progress_header.dart';
import 'registration_step_intro.dart';
import 'registration_step_meta.dart';

/// Layout shared by every onboarding step: progress header, scrollable
/// form body (intro + fields) and a sticky bottom action.
class RegistrationStepScaffold extends StatelessWidget {
  final int step;
  final RegistrationStepMeta meta;
  final GlobalKey<FormState> formKey;
  final Widget child;
  final Widget bottom;
  final VoidCallback onBack;
  final VoidCallback onClose;

  const RegistrationStepScaffold({
    super.key,
    required this.step,
    required this.meta,
    required this.formKey,
    required this.child,
    required this.bottom,
    required this.onBack,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RegistrationProgressHeader(
          step: step,
          total: registrationStepCount,
          onBack: onBack,
          onClose: onClose,
        ),
        Expanded(
          child: SingleChildScrollView(
            key: PageStorageKey('registration_step_$step'),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RegistrationStepIntro(meta: meta),
                      const SizedBox(height: 24),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: KeyedSubtree(
                          key: ValueKey('registration_body_$step'),
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        bottom,
      ],
    );
  }
}
