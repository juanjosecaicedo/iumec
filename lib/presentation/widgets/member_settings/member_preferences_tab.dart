import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/member_settings.dart';
import '../../providers/member_settings_provider.dart';

class MemberPreferencesTab extends StatefulWidget {
  final MemberFullProfile profile;
  const MemberPreferencesTab({super.key, required this.profile});

  @override
  State<MemberPreferencesTab> createState() => _MemberPreferencesTabState();
}

class _MemberPreferencesTabState extends State<MemberPreferencesTab> {
  late MemberPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _prefs = widget.profile.preferences;
  }

  Future<void> _save(MemberSettingsProvider p) async {
    final ok = await p.savePreferences(
      memberId: widget.profile.id,
      preferences: _prefs,
    );
    if (!mounted) return;
    final msg = ok
        ? context.tr('Preferencias guardadas')
        : (p.actionError ?? context.tr('No se pudo guardar los cambios.'));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MemberSettingsProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: Text(context.tr('Notificaciones Push')),
          value: _prefs.notifyPush,
          onChanged: (v) => setState(() => _prefs = _prefs.copyWith(notifyPush: v)),
        ),
        SwitchListTile(
          title: Text(context.tr('Notificaciones WhatsApp')),
          value: _prefs.notifyWhatsapp,
          onChanged: (v) =>
              setState(() => _prefs = _prefs.copyWith(notifyWhatsapp: v)),
        ),
        SwitchListTile(
          title: Text(context.tr('Notificaciones por Correo')),
          value: _prefs.notifyEmail,
          onChanged: (v) =>
              setState(() => _prefs = _prefs.copyWith(notifyEmail: v)),
        ),
        SwitchListTile(
          title: Text(context.tr('Mostrar mi cumpleaños en comunidad')),
          value: _prefs.showBirthdayInCommunity,
          onChanged: (v) => setState(
              () => _prefs = _prefs.copyWith(showBirthdayInCommunity: v)),
        ),
        const SizedBox(height: 12),
        Text(context.tr('Idioma preferido'),
            style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Español'),
              selected: _prefs.preferredLanguage == 'es',
              onSelected: (_) => setState(
                  () => _prefs = _prefs.copyWith(preferredLanguage: 'es')),
            ),
            ChoiceChip(
              label: const Text('English'),
              selected: _prefs.preferredLanguage == 'en',
              onSelected: (_) => setState(
                  () => _prefs = _prefs.copyWith(preferredLanguage: 'en')),
            ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: LuminaFaithDesignSystem.primary,
              padding: const EdgeInsets.symmetric(vertical: 14)),
          onPressed: p.submitting ? null : () => _save(p),
          child: Text(context.tr('Guardar Preferencias')),
        ),
      ],
    );
  }
}
