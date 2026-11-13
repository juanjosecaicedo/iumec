import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../providers/registration_provider.dart';
import 'registration_error_banner.dart';

import '../../../core/l10n/app_strings.dart';
class RegistrationFormFooter extends StatelessWidget {
  final RegistrationProvider provider;
  final int currentStep;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  const RegistrationFormFooter({
    super.key,
    required this.provider,
    required this.currentStep,
    required this.onPrev,
    required this.onNext,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isLoading = provider.status == RegistrationStatus.loading;
    return Column(
      children: [
        if (provider.status == RegistrationStatus.error) ...[
          RegistrationErrorBanner(
            message: provider.errorMessage ?? 'Error desconocido',
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        ],
        Row(
          children: [
            if (currentStep > 0) ...[
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusMd,
                    ),
                  ),
                ),
                onPressed: isLoading ? null : onPrev,
                child: Text(context.tr('Atrás')),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LuminaFaithDesignSystem.primaryContainer,
                  foregroundColor: const Color(0xFF082100),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusMd,
                    ),
                  ),
                  elevation: 1,
                ),
                onPressed: isLoading
                    ? null
                    : (currentStep < 2 ? onNext : onSubmit),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF082100),
                        ),
                      )
                    : Text(
                        currentStep < 2
                            ? 'Siguiente paso'
                            : 'Completar Registro',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
