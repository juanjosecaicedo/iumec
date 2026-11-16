import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/member_settings.dart';
import '../../providers/member_settings_provider.dart';
import 'add_family_member_dialog.dart';

class MemberFamilyTab extends StatelessWidget {
  final MemberFullProfile profile;
  const MemberFamilyTab({super.key, required this.profile});

  Future<void> _add(BuildContext context, MemberSettingsProvider p) async {
    final res = await showAddFamilyMemberDialog(context);
    if (res == null || !context.mounted) return;
    final ok = await p.addFamilyMember(
      memberId: profile.id,
      targetDocumentNumber: res.$1,
      relationship: res.$2,
    );
    if (!context.mounted) return;
    final msg = ok
        ? context.tr('Familiar agregado')
        : (p.actionError ?? context.tr('No se pudo agregar el familiar.'));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MemberSettingsProvider>();
    final family = profile.family;
    final members = family?.members ?? const <FamilyMemberItem>[];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (family != null)
          Text(
            family.name,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        const SizedBox(height: 10),
        if (members.isEmpty)
          Text(
            context.tr('Aún no has vinculado familiares a tu hogar.'),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          )
        else
          for (final m in members)
            Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(m.fullName),
                subtitle: Text(m.relationship),
                trailing: m.memberId == profile.id
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: LuminaFaithDesignSystem.error),
                        onPressed: p.submitting
                            ? null
                            : () => p.removeFamilyMember(
                                  familyMemberId: m.id,
                                  memberId: profile.id,
                                ),
                      ),
              ),
            ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: LuminaFaithDesignSystem.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: p.submitting ? null : () => _add(context, p),
          icon: const Icon(Icons.person_add_alt_1_outlined),
          label: Text(context.tr('Agregar Familiar')),
        ),
      ],
    );
  }
}
