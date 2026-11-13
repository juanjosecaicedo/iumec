import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/app_settings_provider.dart';
import 'settings_option_tile.dart';

class LanguageSelectorCard extends StatelessWidget {
  const LanguageSelectorCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    final apiLang = context.watch<AppConfigProvider>().config?.systemLanguage;
    final strings = AppStrings.of(context);
    final selected = settings.selectedLanguageCode;
    final apiLangLabel =
        (apiLang ?? 'es').toLowerCase().startsWith('en')
            ? strings.english
            : strings.spanish;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              strings.languageTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          SettingsOptionTile(
            icon: Icons.cloud_sync_outlined,
            title: strings.languageApiDefault,
            subtitle: strings.languageApiDefaultDesc(apiLangLabel),
            selected: selected == null,
            onTap: () => settings.setLanguageCode(null),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          SettingsOptionTile(
            icon: Icons.translate,
            title: strings.spanish,
            subtitle: 'Español (ES)',
            selected: selected == 'es',
            onTap: () => settings.setLanguageCode('es'),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          SettingsOptionTile(
            icon: Icons.language,
            title: strings.english,
            subtitle: 'English (EN)',
            selected: selected == 'en',
            onTap: () => settings.setLanguageCode('en'),
          ),
        ],
      ),
    );
  }
}
