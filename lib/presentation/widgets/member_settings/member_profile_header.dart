import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_settings.dart';

/// Avatar with initials, full name and identity document.
class MemberProfileHeader extends StatelessWidget {
  final MemberFullProfile profile;
  const MemberProfileHeader({super.key, required this.profile});

  String get _initials {
    final first = profile.firstName.trim();
    final last = profile.lastName.trim();
    return [first, last]
        .where((s) => s.isNotEmpty)
        .map((s) => s.characters.first.toUpperCase())
        .join();
  }

  static String docTypeLabel(BuildContext context, String? raw) {
    return switch (raw) {
      'national_id' => context.tr('Cédula de ciudadanía'),
      'identity_card' => context.tr('Tarjeta de identidad'),
      'passport' => context.tr('Pasaporte'),
      'foreign_id' => context.tr('Cédula de extranjería'),
      'other' => context.tr('Otro'),
      _ => raw?.isNotEmpty == true ? raw! : context.tr('Documento de Identidad'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final name = profile.fullName.isNotEmpty
        ? profile.fullName
        : '${profile.firstName} ${profile.lastName}'.trim();
    return Column(
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: cs.onSurface,
          foregroundColor: cs.surface,
          child: Text(
            _initials,
            style: text.headlineSmall?.copyWith(
              color: cs.surface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          textAlign: TextAlign.center,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${docTypeLabel(context, profile.documentType)} · '
          '${profile.documentNumber}',
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
