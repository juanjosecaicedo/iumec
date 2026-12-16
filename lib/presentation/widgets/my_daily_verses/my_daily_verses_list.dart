import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/my_daily_verses_provider.dart';
import '../../screens/my_daily_verses/my_daily_verse_detail_screen.dart';
import 'my_daily_verse_card.dart';
import 'my_daily_verses_empty.dart';

/// The member's verses under the current filter, with "Ver más".
class MyDailyVersesList extends StatelessWidget {
  const MyDailyVersesList({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyDailyVersesProvider>();
    final items = provider.items;
    if (provider.loading && items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (items.isEmpty) return MyDailyVersesEmpty(error: provider.error);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items) ...[
          MyDailyVerseCard(
            item: item,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => MyDailyVerseDetailScreen(item: item)),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (provider.hasMore)
          Center(
            child: TextButton(
              onPressed: provider.loading ? null : provider.loadMore,
              child: Text(context.tr('Ver más')),
            ),
          ),
      ],
    );
  }
}
