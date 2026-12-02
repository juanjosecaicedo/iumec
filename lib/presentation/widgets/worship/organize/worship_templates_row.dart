import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_templates_provider.dart';
import '../templates/worship_templates_nav.dart';
import 'worship_organize_row.dart';

/// The "Plantillas" row of the organizer panel. It loads its own summary; a
/// failure leaves the subtitle empty instead of breaking the panel.
class WorshipTemplatesRow extends StatefulWidget {
  /// Only tests pass one; the app resolves it.
  final WorshipTemplatesProvider? provider;
  const WorshipTemplatesRow({super.key, this.provider});

  @override
  State<WorshipTemplatesRow> createState() => _State();
}

class _State extends State<WorshipTemplatesRow> {
  late final WorshipTemplatesProvider? _provider =
      widget.provider ??
      (sl.isRegistered<WorshipTemplatesProvider>()
          ? sl<WorshipTemplatesProvider>()
          : null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider?.load();
    });
  }

  String _subtitle(BuildContext context) {
    final p = _provider;
    if (p == null || !p.loaded) return '';
    final names = p.templates.map((t) => t.name).take(3).join(', ');
    return names.isEmpty ? context.tr('Sin plantillas') : names;
  }

  @override
  Widget build(BuildContext context) {
    final p = _provider;
    if (p == null) {
      return WorshipOrganizeRow(
        icon: Icons.dashboard_outlined,
        title: 'Plantillas',
        subtitle: '',
        onTap: () {},
      );
    }
    return ListenableBuilder(
      listenable: p,
      builder: (_, _) => WorshipOrganizeRow(
        icon: Icons.dashboard_outlined,
        title: 'Plantillas',
        subtitle: _subtitle(context),
        onTap: () async {
          await openWorshipTemplates(context, p);
          if (mounted) p.load();
        },
      ),
    );
  }
}
