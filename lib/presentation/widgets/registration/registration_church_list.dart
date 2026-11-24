import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/church.dart';
import '../../providers/church_selector_provider.dart';
import 'registration_church_tile.dart';

/// Loading / error / empty / list states of the church picker.
class RegistrationChurchList extends StatelessWidget {
  final ChurchSelectorProvider provider;
  final String? selectedId;
  final ValueChanged<Church> onSelected;

  const RegistrationChurchList({
    super.key,
    required this.provider,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final churches = provider.churches;

    if (provider.isLoading && churches.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (provider.error != null && churches.isEmpty) {
      return Column(
        children: [
          Text(
            context.tr(provider.error!),
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
          TextButton(
            onPressed: provider.retry,
            child: Text(context.tr('Reintentar')),
          ),
        ],
      );
    }
    if (churches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          context.tr('No encontramos sedes con ese nombre.'),
          textAlign: TextAlign.center,
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final church in churches) ...[
          RegistrationChurchTile(
            key: ValueKey('church_${church.id}'),
            church: church,
            selected: church.id == selectedId,
            onTap: () => onSelected(church),
          ),
          const SizedBox(height: 10),
        ],
        if (provider.hasMore)
          provider.isLoadingMore
              ? const Center(child: CircularProgressIndicator())
              : TextButton(
                  onPressed: provider.loadMore,
                  child: Text(context.tr('Ver más sedes')),
                ),
      ],
    );
  }
}
