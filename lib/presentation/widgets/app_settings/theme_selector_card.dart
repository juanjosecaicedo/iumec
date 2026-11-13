import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/app_settings.dart';
import '../../providers/app_settings_provider.dart';
import 'settings_option_tile.dart';

class ThemeSelectorCard extends StatelessWidget {
  const ThemeSelectorCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    final strings = AppStrings.of(context);
    final current = settings.themeMode;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              strings.themeTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          SettingsOptionTile(
            icon: Icons.brightness_auto_outlined,
            title: strings.themeSystem,
            subtitle: strings.themeSystemDesc,
            selected: current == AppThemeMode.system,
            onTap: () => settings.setThemeMode(AppThemeMode.system),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          SettingsOptionTile(
            icon: Icons.light_mode_outlined,
            title: strings.themeLight,
            subtitle: strings.themeLightDesc,
            selected: current == AppThemeMode.light,
            onTap: () => settings.setThemeMode(AppThemeMode.light),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          SettingsOptionTile(
            icon: Icons.dark_mode_outlined,
            title: strings.themeDark,
            subtitle: strings.themeDarkDesc,
            selected: current == AppThemeMode.dark,
            onTap: () => settings.setThemeMode(AppThemeMode.dark),
          ),
        ],
      ),
    );
  }
}
