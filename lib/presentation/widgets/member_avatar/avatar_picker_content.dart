import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_avatar.dart';
import '../../providers/member_avatar_provider.dart';
import 'avatar_initials_row.dart';
import 'avatar_photo_options.dart';
import 'avatar_preset_grid.dart';

/// What the active tab shows: the pack and the initials colors, or the photo options.
class AvatarPickerContent extends StatelessWidget {
  final int tab;
  final String name;
  final String? selectedPreset;
  final String? selectedInitials;
  final ValueChanged<AvatarPreset> onPreset;
  final ValueChanged<String> onInitials;
  final ValueChanged<ImageSource> onPickPhoto;

  const AvatarPickerContent({
    super.key,
    required this.tab,
    required this.name,
    required this.selectedPreset,
    required this.selectedInitials,
    required this.onPreset,
    required this.onInitials,
    required this.onPickPhoto,
  });

  @override
  Widget build(BuildContext context) {
    if (tab == 1) return AvatarPhotoOptions(onPick: onPickPhoto);
    final p = context.watch<MemberAvatarProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (p.loadingPresets)
          const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
        else if (p.presets.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                Text(p.error ?? context.tr('No hay avatares disponibles.'), textAlign: TextAlign.center),
                TextButton(onPressed: p.loadPresets, child: Text(context.tr('Reintentar'))),
              ],
            ),
          )
        else
          AvatarPresetGrid(presets: p.presets, selected: selectedPreset, onSelected: onPreset),
        AvatarInitialsRow(name: name, selected: selectedInitials, onSelected: onInitials),
      ],
    );
  }
}
