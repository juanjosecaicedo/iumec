import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';
import '../../../domain/entities/public_registration_response.dart';
import '../../providers/events_provider.dart';
import '../../providers/member_session_provider.dart';
import 'member_inscription_section.dart';
import 'registration_success_dialog.dart';

import '../../../core/l10n/app_strings.dart';
class InscriptionBottomSheet extends StatefulWidget {
  final PublicEvent event;
  final MemberSessionProvider? session;

  const InscriptionBottomSheet({super.key, required this.event, this.session});

  static Future<void> show(
    BuildContext context,
    PublicEvent event, {
    EventsProvider? provider,
  }) {
    EventsProvider? existingProvider = provider;
    if (existingProvider == null) {
      try {
        existingProvider = context.read<EventsProvider>();
      } catch (_) {
        existingProvider = null;
      }
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        if (existingProvider != null) {
          return ChangeNotifierProvider.value(
            value: existingProvider,
            child: InscriptionBottomSheet(event: event),
          );
        }
        return ChangeNotifierProvider(
          create: (_) => sl<EventsProvider>(),
          child: InscriptionBottomSheet(event: event),
        );
      },
    );
  }

  @override
  State<InscriptionBottomSheet> createState() => _InscriptionBottomSheetState();
}

class _InscriptionBottomSheetState extends State<InscriptionBottomSheet> {
  bool _isMember = true;
  final _formKey = GlobalKey<FormState>();

  // Guest controllers
  final _guestNameCtrl = TextEditingController();
  final _guestEmailCtrl = TextEditingController();
  final _guestPhoneCtrl = TextEditingController();
  final _guestDocCtrl = TextEditingController();

  @override
  void dispose() {
    _guestNameCtrl.dispose();
    _guestEmailCtrl.dispose();
    _guestPhoneCtrl.dispose();
    _guestDocCtrl.dispose();
    super.dispose();
  }

  late final MemberSessionProvider _session =
      widget.session ?? sl<MemberSessionProvider>();

  Future<void> _submitMemberRegistration(
    EventsProvider provider,
    int memberId,
  ) async {
    final response = await provider.registerForEvent(
      eventId: widget.event.id,
      isMember: true,
      memberId: memberId,
    );
    if (mounted) _showResult(provider, response);
  }

  void _showResult(EventsProvider provider, PublicRegistrationResponse? response) {
    if (response != null) {
      Navigator.pop(context); // Close bottom sheet
      RegistrationSuccessDialog.show(context, widget.event, response);
    } else if (provider.registrationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.registrationError!),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _submitGuestRegistration(EventsProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final response = await provider.registerForEvent(
      eventId: widget.event.id,
      isMember: false,
      fullName: _guestNameCtrl.text.trim(),
      email: _guestEmailCtrl.text.trim(),
      phone: _guestPhoneCtrl.text.trim(),
      documentNumber: _guestDocCtrl.text.trim(),
    );

    if (mounted) _showResult(provider, response);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final provider = context.watch<EventsProvider>();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.secondaryContainer,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header Title
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('Inscripción al Evento'),
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            Text(
              widget.event.title,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 20),

            // Member Selector Switch / SegmentedButton
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(context.tr('Soy Miembro')),
                  icon: Icon(Icons.verified_user_outlined, size: 18),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(context.tr('Soy Invitado')),
                  icon: Icon(Icons.person_add_outlined, size: 18),
                ),
              ],
              selected: {_isMember},
              onSelectionChanged: (set) {
                setState(() => _isMember = set.first);
              },
            ),
            const SizedBox(height: 20),

            // Mode 1: signed-in member
            if (_isMember)
              MemberInscriptionSection(
                session: _session,
                isRegistering: provider.isRegistering,
                confirmLabel: widget.event.isPaid
                    ? 'Confirmar Inscripción (${widget.event.formattedPrice})'
                    : 'Confirmar Mi Inscripción',
                onConfirm: (memberId) =>
                    _submitMemberRegistration(provider, memberId),
              )
            // Mode 2: Guest Form
            else ...[
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _guestNameCtrl,
                      decoration: LuminaFaithDesignSystem.fieldDecoration(
                        label: context.tr('Nombre Completo *'),
                        hint: 'Ej. Juan Pérez',
                        icon: Icons.person_outline,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Campo obligatorio'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _guestEmailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: LuminaFaithDesignSystem.fieldDecoration(
                        label: context.tr('Correo Electrónico *'),
                        hint: 'ejemplo@correo.com',
                        icon: Icons.email_outlined,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty)
                          return 'Campo obligatorio';
                        if (!val.contains('@')) return 'Correo no válido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _guestPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: LuminaFaithDesignSystem.fieldDecoration(
                        label: context.tr('Teléfono / Móvil'),
                        hint: '3001234567',
                        icon: Icons.phone_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _guestDocCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LuminaFaithDesignSystem.fieldDecoration(
                        label: context.tr('Documento de Identidad'),
                        hint: 'Cédula o Identificación',
                        icon: Icons.badge_outlined,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: provider.isRegistering
                            ? null
                            : () => _submitGuestRegistration(provider),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              LuminaFaithDesignSystem.radiusFull,
                            ),
                          ),
                        ),
                        child: provider.isRegistering
                            ? const CircularProgressIndicator()
                            : Text(
                                widget.event.isPaid
                                    ? 'Inscribirme (${widget.event.formattedPrice})'
                                    : 'Inscribirme Gratis',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
