import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';
import '../widgets/app_settings/language_selector_card.dart';
import '../widgets/app_settings/theme_selector_card.dart';

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            strings.appearanceSection,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          const ThemeSelectorCard(),
          const SizedBox(height: 24),
          Text(
            strings.languageSection,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          const LanguageSelectorCard(),
        ],
      ),
    );
  }
}
