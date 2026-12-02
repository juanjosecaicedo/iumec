import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';

/// Error view shown when an existing song cannot be loaded for editing.
class SongFormLoadError extends StatelessWidget {
  final String? error;
  final VoidCallback onRetry;
  const SongFormLoadError({super.key, this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) => PrayerEmptyOrErrorView(
    icon: Icons.error_outline,
    title: context.tr('No se pudo cargar'),
    subtitle: context.tr(error ?? 'No se pudo cargar la canción.'),
    actionLabel: 'Reintentar',
    onAction: onRetry,
  );
}

/// Error message (if any) and the save button at the end of the song form.
class SongFormActions extends StatelessWidget {
  final String? error;
  final bool saving;
  final VoidCallback onSave;

  const SongFormActions({
    super.key,
    required this.saving,
    required this.onSave,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (error != null)
          Text(
            context.tr(error!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: saving ? null : onSave,
          child: Text(context.tr('Guardar')),
        ),
      ],
    );
  }
}
