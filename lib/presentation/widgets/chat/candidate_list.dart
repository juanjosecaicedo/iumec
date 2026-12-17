import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/team_candidates_provider.dart';
import '../prayer_requests/prayer_empty_error_view.dart';
import 'candidate_tile.dart';

/// People found, loading the next page near the end.
class CandidateList extends StatelessWidget {
  final TeamCandidatesProvider provider;
  final VoidCallback onRetry;

  const CandidateList({
    super.key,
    required this.provider,
    required this.onRetry,
  });

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 200) provider.loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final items = provider.items;
        if (items.isEmpty) {
          if (provider.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final error = provider.error;
          if (error != null) {
            return PrayerEmptyOrErrorView(
              icon: Icons.error_outline,
              title: context.tr('No se pudieron cargar las personas'),
              subtitle: context.tr(error),
              actionLabel: 'Reintentar',
              onAction: onRetry,
            );
          }
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                context.tr('Nadie de tu iglesia coincide con esa búsqueda.'),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: ListView.builder(
            itemCount: items.length + (provider.loading ? 1 : 0),
            itemBuilder: (_, i) => i == items.length
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : CandidateTile(
                    person: items[i],
                    selected: provider.isSelected(items[i]),
                    onTap: () => provider.toggle(items[i]),
                  ),
          ),
        );
      },
    );
  }
}
