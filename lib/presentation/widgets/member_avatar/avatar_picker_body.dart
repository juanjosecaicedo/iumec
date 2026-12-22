import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_avatar.dart';
import '../../providers/member_avatar_provider.dart';
import '../../screens/avatar_crop_screen.dart';
import 'avatar_photo_picking.dart';
import 'avatar_picker_content.dart';
import 'avatar_picker_footer.dart';
import 'avatar_picker_preview.dart';
import 'avatar_picker_tabs.dart';
import 'avatar_selection.dart';

class AvatarPickerBody extends StatefulWidget {
  final ScrollController scrollController;
  final int memberId;
  final String name;
  final MemberAvatar current;
  final String title;

  const AvatarPickerBody({super.key, required this.scrollController, required this.memberId, required this.name, required this.current, required this.title});

  @override
  State<AvatarPickerBody> createState() => _AvatarPickerBodyState();
}

class _AvatarPickerBodyState extends State<AvatarPickerBody> {
  late int _tab = widget.current.type == MemberAvatarType.photo ? 1 : 0;
  late AvatarSelection _sel = AvatarSelection.from(widget.current);

  Future<void> _pick(ImageSource source) async {
    final picked = await pickAvatarPhotoOrWarn(context, source);
    if (picked == null || !mounted) return;
    final framed = await AvatarCropScreen.open(context, picked);
    if (framed != null && mounted) setState(() => _sel = _sel.withPhoto(framed));
  }

  Future<void> _run(Future<bool> Function(MemberAvatarProvider p) action) async {
    final p = context.read<MemberAvatarProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (await action(p)) {
      navigator.pop();
    } else if (p.error != null) {
      messenger.showSnackBar(SnackBar(content: Text(p.error!)));
    }
  }

  VoidCallback? get _confirm {
    final id = widget.memberId;
    final (photo, preset, initials) = (_sel.photo, _sel.preset, _sel.initialsColor);
    if (_tab == 1) return photo == null ? null : () => _run((p) => p.uploadPhoto(id, photo));
    if (!_sel.changedFrom(widget.current)) return null;
    if (initials != null) return () => _run((p) => p.chooseInitials(id, initials));
    return () => _run((p) => p.choosePreset(id, preset!));
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<MemberAvatarProvider>().saving;
    final pack = _tab == 0;
    return Column(children: [
      Expanded(
        child: ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            AvatarPickerPreview(
              name: widget.name,
              url: pack ? (_sel.initialsColor != null ? null : _sel.presetUrl ?? widget.current.url) : widget.current.url,
              color: pack ? _sel.previewColor : widget.current.color,
              photo: pack ? null : _sel.photo?.bytes,
            ),
            const SizedBox(height: 16),
            AvatarPickerTabs(value: _tab, onChanged: (v) => setState(() => _tab = v)),
            const SizedBox(height: 16),
            AvatarPickerContent(
              tab: _tab,
              name: widget.name,
              selectedPreset: _sel.preset,
              selectedInitials: _sel.initialsColor,
              onPreset: (p) => setState(() => _sel = _sel.withPreset(p)),
              onInitials: (c) => setState(() => _sel = _sel.withInitials(c)),
              onPickPhoto: _pick,
            ),
          ],
        ),
      ),
      AvatarPickerFooter(
        confirmLabel: pack ? context.tr('Usar este avatar') : context.tr('Usar esta foto'),
        saving: saving,
        onConfirm: _confirm,
        onRemove: widget.current.hasImage ? () => _run((p) => p.remove(widget.memberId)) : null,
      ),
    ]);
  }
}
