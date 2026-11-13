import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'document_lookup_actions.dart';
import 'document_lookup_error_banner.dart';

import '../../../core/l10n/app_strings.dart';
class DocumentLookupCard extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final bool rateLimited;
  final int cooldownSeconds;
  final String? error;
  final VoidCallback onSubmit;

  const DocumentLookupCard({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.rateLimited,
    required this.cooldownSeconds,
    required this.error,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Identifícate con tu Cédula'),
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
              color: LuminaFaithDesignSystem.primary,
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('Ingresa tu número de documento para cargar tus datos personales.'),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            enabled: !isLoading && !rateLimited,
            decoration: LuminaFaithDesignSystem.fieldDecoration(
              label: context.tr('Número de documento'),
              hint: 'Ej: 1020456789',
              icon: Icons.badge_outlined,
            ),
            onSubmitted: (_) => onSubmit(),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            DocumentLookupErrorBanner(error: error!),
          ],
          const SizedBox(height: 20),
          DocumentLookupActions(
            isLoading: isLoading,
            rateLimited: rateLimited,
            cooldownSeconds: cooldownSeconds,
            onSubmit: onSubmit,
          ),
        ],
      ),
    );
  }
}
