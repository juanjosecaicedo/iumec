import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// "Avatares" or "Mi foto"; the active segment is the green one.
class AvatarPickerTabs extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const AvatarPickerTabs({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: 0, label: Text(context.tr('Avatares')), icon: const Icon(Icons.face_outlined)),
          ButtonSegment(value: 1, label: Text(context.tr('Mi foto')), icon: const Icon(Icons.photo_camera_outlined)),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
