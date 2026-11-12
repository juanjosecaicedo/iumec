import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/churches_provider.dart';
import 'home_social_links_row.dart';
import 'home_surface_card.dart';

class HomeSocialChannelsCard extends StatelessWidget {
  const HomeSocialChannelsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final appConfig = context.watch<AppConfigProvider>().config;
    final churches = context.watch<ChurchesProvider>().churches;
    final urls = resolveSocialUrls(appConfig, churches);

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
                style: LuminaFaithDesignSystem.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: LuminaFaithDesignSystem.onBackground,
                ),
              ),
              Text(
                'Síguenos',
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  color: LuminaFaithDesignSystem.secondary,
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
