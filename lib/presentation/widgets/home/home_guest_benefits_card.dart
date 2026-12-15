import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'home_guest_benefits_grid.dart';

/// What a visitor unlocks by identifying with their ID: daily challenge,
/// Bible word search, attendance and appointments, with the buttons to
/// identify or register. Text beside the benefits on wide cards.
class HomeGuestBenefitsCard extends StatelessWidget {
  final VoidCallback onIdentify;
  final VoidCallback onRegister;
  final VoidCallback onDismiss;

  const HomeGuestBenefitsCard({
    super.key,
    required this.onIdentify,
    required this.onRegister,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= LuminaFaithDesignSystem.expandedBreakpoint;
      final intro = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(context.tr('PARA MIEMBROS'),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: cs.onSurfaceVariant)),
        const SizedBox(height: 6),
        Text(
          context.tr('Identifícate y vive tu iglesia en la app'),
          style: TextStyle(fontSize: wide ? 26 : 21, height: 1.25, fontWeight: FontWeight.w700, color: cs.onSurface),
        ),
      ]);
      final more = Text(
        context.tr('Y más: tus publicaciones, estadísticas y el calendario de tu sede.'),
        style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
      );
      final buttons = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: onIdentify,
          icon: const Icon(Icons.badge_outlined),
          label: Text(context.tr('Identificarme con mi cédula')),
        ),
        TextButton(onPressed: onRegister, child: Text(context.tr('¿Aún no estás registrado? Regístrate'))),
      ]);
      final close = IconButton(
        tooltip: context.tr('Ahora no'),
        onPressed: onDismiss,
        icon: Icon(Icons.close, size: 20, color: cs.onSurfaceVariant),
      );

      return Container(
        padding: EdgeInsets.all(wide ? 24 : 18),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusXl - 4),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: 320,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    intro, const SizedBox(height: 10), more, const SizedBox(height: 16), buttons,
                  ]),
                ),
                const SizedBox(width: 28),
                const Expanded(child: HomeGuestBenefitsGrid(columns: 2)),
                close,
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: intro), close]),
                const SizedBox(height: 14),
                const HomeGuestBenefitsGrid(columns: 2),
                const SizedBox(height: 12),
                more,
                const SizedBox(height: 14),
                buttons,
              ]),
      );
    });
  }
}
