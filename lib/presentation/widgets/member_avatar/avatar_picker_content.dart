import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_avatar.dart';
import '../../providers/member_avatar_provider.dart';
import 'avatar_photo_options.dart';
import 'avatar_preset_grid.dart';

/// What the active tab shows: the pack (with loading and error states) or the photo options.
class AvatarPickerContent extends StatelessWidget {
  final int tab;
  final String? selectedPreset;
  final ValueChanged<AvatarPreset> onPreset;
  final ValueChanged<ImageSource> onPickPhoto;

  const AvatarPickerContent({
    super.key,
    required this.tab,
    required this.selectedPreset,
    required this.onPreset,
    required this.onPickPhoto,
  });

  @override
  Widget build(BuildContext context) {
    if (tab == 1) return AvatarPhotoOptions(onPick: onPickPhoto);
    final p = context.watch<MemberAvatarProvider>();
    if (p.loadingPresets) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (p.presets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(p.error ?? context.tr('No hay avatares disponibles.'), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            TextButton(onPressed: p.loadPresets, child: Text(context.tr('Reintentar'))),
          ],
        ),
      );
    }
    return AvatarPresetGrid(presets: p.presets, selected: selectedPreset, onSelected: onPreset);
  }
}
