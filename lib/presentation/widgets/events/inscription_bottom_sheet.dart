import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';
import '../../providers/events_provider.dart';
import 'registration_success_dialog.dart';

import '../../../core/l10n/app_strings.dart';
class InscriptionBottomSheet extends StatefulWidget {
  final PublicEvent event;

  const InscriptionBottomSheet({super.key, required this.event});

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

  // Member controller
  final _memberDocCtrl = TextEditingController();

  // Guest controllers
  final _guestNameCtrl = TextEditingController();
  final _guestEmailCtrl = TextEditingController();
  final _guestPhoneCtrl = TextEditingController();
  final _guestDocCtrl = TextEditingController();

  @override
  void dispose() {
    _memberDocCtrl.dispose();
    _guestNameCtrl.dispose();
    _guestEmailCtrl.dispose();
    _guestPhoneCtrl.dispose();
    _guestDocCtrl.dispose();
    super.dispose();
  }

  void _onLookupMember(EventsProvider provider) async {
    final doc = _memberDocCtrl.text.trim();
    if (doc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Por favor ingresa tu número de documento.')),
        ),
      );
      return;
    }
    await provider.lookupMember(doc);
  }

  Future<void> _submitMemberRegistration(EventsProvider provider) async {
    final memberData = provider.memberLookupResult;
    final doc = _memberDocCtrl.text.trim();

    final response = await provider.registerForEvent(
      eventId: widget.event.id,
      isMember: true,
      documentNumber: doc,
      memberId: memberData != null
          ? int.tryParse(memberData['id']?.toString() ?? '0')
          : null,
    );

    if (!mounted) return;

    if (response != null) {
      Navigator.pop(context); // Close bottom sheet
      RegistrationSuccessDialog.show(context, widget.event, response);
    } else if (provider.registrationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.registrationError!),
          backgroundColor: LuminaFaithDesignSystem.error,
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

    if (!mounted) return;

    if (response != null) {
      Navigator.pop(context); // Close bottom sheet
      RegistrationSuccessDialog.show(context, widget.event, response);
    } else if (provider.registrationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.registrationError!),
          backgroundColor: LuminaFaithDesignSystem.error,
        ),
      );
    }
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
                color: LuminaFaithDesignSystem.primary,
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
                setState(() {
                  _isMember = set.first;
                  provider.clearMemberLookup();
                });
              },
            ),
            const SizedBox(height: 20),

            // Mode 1: Member Lookup
            if (_isMember) ...[
              Text(
                context.tr('Ingresa tu documento de identidad para validar tu membresía:'),
                style: Theme.of(context).textTheme.bodySmall!,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _memberDocCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LuminaFaithDesignSystem.fieldDecoration(
                        label: context.tr('Número de documento'),
                        hint: 'Ej. 1012345678',
                        icon: Icons.badge_outlined,
                      ),
                      onSubmitted: (_) => _onLookupMember(provider),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: provider.isLookingUpMember
                          ? null
                          : () => _onLookupMember(provider),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LuminaFaithDesignSystem.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            LuminaFaithDesignSystem.radiusDefault,
                          ),
                        ),
                      ),
                      child: provider.isLookingUpMember
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(context.tr('Buscar')),
                    ),
                  ),
                ],
              ),
              if (provider.memberLookupError != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: LuminaFaithDesignSystem.errorContainer.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusDefault,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 18,
                        color: LuminaFaithDesignSystem.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.memberLookupError!,
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: LuminaFaithDesignSystem.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (provider.memberLookupResult != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: LuminaFaithDesignSystem.primaryContainer.withValues(
                      alpha: 0.12,
                    ),
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusLg,
                    ),
                    border: Border.all(
                      color: LuminaFaithDesignSystem.primary.withValues(
                        alpha: 0.3,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: LuminaFaithDesignSystem.primary,
                        child: Icon(Icons.check, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.memberLookupResult!['full_name'] ??
                                  'Miembro Confirmado',
                              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (provider.memberLookupResult!['email'] != null)
                              Text(
                                provider.memberLookupResult!['email'],
                                style: Theme.of(context).textTheme.bodySmall!,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: provider.isRegistering
                        ? null
                        : () => _submitMemberRegistration(provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LuminaFaithDesignSystem.primaryContainer,
                      foregroundColor: const Color(0xFF082100),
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
                                ? 'Confirmar Inscripción (${widget.event.formattedPrice})'
                                : 'Confirmar Mi Inscripción',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ]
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
                          backgroundColor:
                              LuminaFaithDesignSystem.primaryContainer,
                          foregroundColor: const Color(0xFF082100),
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
