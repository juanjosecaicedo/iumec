import 'package:flutter/material.dart';
import '../../../design_system.dart';
import '../../providers/new_appointment_provider.dart';
import '../gradient_header.dart';
import 'appointment_categories_error.dart';
import 'appointment_form.dart';

class AppointmentCard extends StatelessWidget {
  final NewAppointmentProvider provider;
  final AppointmentForm form;

  const AppointmentCard({
    super.key,
    required this.provider,
    required this.form,
  });

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final isLoading = provider.status == NewAppointmentStatus.loadingCategories;
    final isCatError =
        provider.status == NewAppointmentStatus.error &&
        provider.categories.isEmpty;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const GradientHeader(
              title: 'Nueva cita',
              subtitle: 'Completa los datos para agendar tu cita',
              showBackButton: true,
            ),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(
                      LuminaFaithDesignSystem.getCardPadding(context),
                    ),
                    child: isLoading
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 80),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : isCatError
                        ? AppointmentCategoriesError(
                            message:
                                provider.error ?? 'Error al cargar categorías.',
                            onRetry: provider.loadCategories,
                          )
                        : form,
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
