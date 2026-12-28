import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'home_social_channels_card.dart';

/// The church's channels and its full name, at the end of the home.
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
    child: Column(
      children: [
        const HomeSocialChannelsCard(),
        const SizedBox(height: 12),
        Text(
          context.tr('Iglesia Unión Misionera Evangélica Colombia'),
          textAlign: TextAlign.center,
          style: LuminaFaithDesignSystem.interText(13, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    ),
  );
}
