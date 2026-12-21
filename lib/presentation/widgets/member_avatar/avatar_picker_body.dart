import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_avatar.dart';
import '../../providers/member_avatar_provider.dart';
import 'avatar_photo_picking.dart';
import 'avatar_picker_content.dart';
import 'avatar_picker_footer.dart';
import 'avatar_picker_preview.dart';
import 'avatar_picker_tabs.dart';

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
  late String? _preset = widget.current.preset;
  String? _presetUrl;
  AvatarPhoto? _photo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<MemberAvatarProvider>().loadPresets());
  }

  Future<void> _pick(ImageSource source) async {
    final photo = await pickAvatarPhotoOrWarn(context, source);
    if (photo != null && mounted) setState(() => _photo = photo);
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
    final photo = _photo;
    final preset = _preset;
    if (_tab == 1) return photo == null ? null : () => _run((p) => p.uploadPhoto(widget.memberId, photo));
    final unchanged = widget.current.type == MemberAvatarType.preset && preset == widget.current.preset;
    return preset == null || unchanged ? null : () => _run((p) => p.choosePreset(widget.memberId, preset));
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<MemberAvatarProvider>().saving;
    final showPhoto = _tab == 1 && _photo != null;
    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        AvatarPickerPreview(
          name: widget.name,
          url: _tab == 0 ? (_presetUrl ?? widget.current.url) : widget.current.url,
          photo: showPhoto ? _photo!.bytes : null,
        ),
        const SizedBox(height: 16),
        AvatarPickerTabs(value: _tab, onChanged: (v) => setState(() => _tab = v)),
        const SizedBox(height: 16),
        AvatarPickerContent(
          tab: _tab,
          selectedPreset: _preset,
          onPreset: (p) => setState(() {
            _preset = p.key;
            _presetUrl = p.url;
          }),
          onPickPhoto: _pick,
        ),
        const SizedBox(height: 16),
        AvatarPickerFooter(
          confirmLabel: _tab == 1 ? context.tr('Usar esta foto') : context.tr('Usar este avatar'),
          saving: saving,
          onConfirm: _confirm,
          onRemove: widget.current.hasImage ? () => _run((p) => p.remove(widget.memberId)) : null,
        ),
      ],
    );
  }
}
