import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'birthday_cake_badge.dart';
import 'confetti_burst.dart';

/// The birthday greeting at the top of the home screen, with confetti. "Gracias"
/// throws the confetti again; the ✕ hides it until tomorrow.
class HomeBirthdayCard extends StatefulWidget {
  final String firstName;
  final String? churchName;
  final VoidCallback onDismiss;
  final VoidCallback onOpenCommunity;

  const HomeBirthdayCard({
    super.key,
    required this.firstName,
    required this.churchName,
    required this.onDismiss,
    required this.onOpenCommunity,
  });

  @override
  State<HomeBirthdayCard> createState() => _HomeBirthdayCardState();
}

class _HomeBirthdayCardState extends State<HomeBirthdayCard> {
  int _play = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ink = cs.onInverseSurface;
    final church = widget.churchName ?? context.tr('tu iglesia');

    return ClipRRect(
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusXl - 2),
      child: Container(
        color: cs.inverseSurface,
        child: Stack(children: [
          Positioned.fill(child: ConfettiBurst(colors: birthdayConfettiColors(cs), playKey: _play)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const BirthdayCakeBadge(size: 56),
                const Spacer(),
                IconButton(
                  tooltip: context.tr('Ocultar hasta mañana'),
                  onPressed: widget.onDismiss,
                  icon: Icon(Icons.close, color: ink.withValues(alpha: 0.7)),
                ),
              ]),
              const SizedBox(height: 12),
              Text(context.tr('HOY ES TU DÍA'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: cs.inversePrimary)),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    '${context.tr('¡Feliz cumpleaños')}, ${widget.firstName}!',
                    style: TextStyle(fontSize: 26, height: 1.2, fontWeight: FontWeight.w700, color: ink),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${context.tr('Toda la familia de')} $church ${context.tr('celebra tu vida hoy. Que Dios te bendiga en este nuevo año.')}',
                    style: TextStyle(fontSize: 15, height: 1.45, color: ink.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => setState(() => _play++),
                        child: Text(context.tr('¡Gracias!')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ink,
                          side: BorderSide(color: ink.withValues(alpha: 0.35)),
                        ),
                        onPressed: widget.onOpenCommunity,
                        child: Text(context.tr('Quién más cumple')),
                      ),
                    ),
                  ]),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
