import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/churches_provider.dart';
import 'home_social_links_row.dart';
import 'home_surface_card.dart';

import '../../../core/l10n/app_strings.dart';
class HomeSocialChannelsCard extends StatelessWidget {
  const HomeSocialChannelsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final appConfig = context.watch<AppConfigProvider>().config;
    final churches = context.watch<ChurchesProvider>().churches;
    final urls = resolveSocialUrls(appConfig, churches);

    final cs = Theme.of(context).colorScheme;
    return HomeSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Canales Oficiales ${AppConstants.appName}',
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: cs.onSurface,
                ),
              ),
              Text(
                context.tr('Síguenos'),
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: cs.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          HomeSocialLinksRow(urls: urls),
        ],
      ),
    );
  }
}
