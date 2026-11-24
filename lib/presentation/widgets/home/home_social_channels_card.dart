import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/home_formatters.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/churches_provider.dart';
import 'home_social_links_row.dart';

/// Official social channels shown as a compact, centered row of icons
/// (no card and no title) just above the home footer.
class HomeSocialChannelsCard extends StatelessWidget {
  const HomeSocialChannelsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final appConfig = context.watch<AppConfigProvider>().config;
    final churches = context.watch<ChurchesProvider>().churches;
    final urls = resolveSocialUrls(appConfig, churches);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(child: HomeSocialLinksRow(urls: urls)),
    );
  }
}
