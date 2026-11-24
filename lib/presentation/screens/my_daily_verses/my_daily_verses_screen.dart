import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_daily_verses_provider.dart';
import '../../widgets/my_daily_verses/my_daily_verse_card.dart';
import '../../widgets/my_daily_verses/my_daily_verses_empty.dart';
import '../../widgets/my_daily_verses/my_daily_verses_filter_chips.dart';
import '../../widgets/my_daily_verses/my_daily_verses_header.dart';
import 'my_daily_verse_detail_screen.dart';

class MyDailyVersesScreen extends StatelessWidget {
  const MyDailyVersesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyDailyVersesProvider>();
    final profile = context.read<MemberSessionProvider>().profile;
    final items = provider.items;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mis publicaciones'))),
      body: RefreshIndicator(
        onRefresh: () => provider.load(memberId: profile?.id, documentNumber: profile?.documentNumber),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            MyDailyVersesHeader(totals: provider.totals),
            const SizedBox(height: 18),
            MyDailyVersesFilterChips(
              selected: provider.filter,
              onSelected: provider.setFilter,
            ),
            const SizedBox(height: 12),
            if (provider.loading && items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              MyDailyVersesEmpty(error: provider.error)
            else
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
        ),
      ),
    );
  }
}
