import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/small_group.dart';

class SmallGroupMembersSection extends StatelessWidget {
  final SmallGroup group;
  final bool submitting;
  final void Function(int targetMemberId) onApprove;

  const SmallGroupMembersSection({
    super.key,
    required this.group,
    required this.submitting,
    required this.onApprove,
  });

  @override
  Widget build(BuildContext context) {
    if (group.members.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          context.tr('Integrantes'),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (final m in group.members)
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              title: Text(m.fullName, style: const TextStyle(fontSize: 14)),
              subtitle: Text(m.role, style: const TextStyle(fontSize: 12)),
              trailing: m.isPending && group.isLeader
                  ? FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: LuminaFaithDesignSystem.primary),
                      onPressed: submitting ? null : () => onApprove(m.memberId),
                      child: Text(context.tr('Aprobar')),
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}
