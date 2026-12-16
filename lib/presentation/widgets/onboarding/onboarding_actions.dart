import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'onboarding_layout_props.dart';
import 'onboarding_steps.dart';

/// Back and next (with "Omitir" beside them on wide screens), or on the last
/// step the three ways to start.
class OnboardingActions extends StatelessWidget {
  final OnboardingLayoutProps props;
  final bool wide;
  const OnboardingActions({super.key, required this.props, this.wide = false});

  @override
  Widget build(BuildContext context) {
    const tall = Size(0, 54);
    final p = props;
    final cs = Theme.of(context).colorScheme;
    // The design asks for a solid green main button here, not the theme's
    // light green tonal one.
    final solid = FilledButton.styleFrom(
      minimumSize: tall,
      backgroundColor: cs.primary,
      foregroundColor: cs.onPrimary,
    );

    if (p.isLast && p.identified) {
      // Already signed in: identifying or registering again makes no sense.
      final enter = FilledButton(
        style: solid,
        onPressed: p.busy ? null : () => p.onExit(OnboardingExit.explore),
        child: Text(context.tr('Ir al inicio')),
      );
      return wide ? Wrap(children: [enter]) : SizedBox(width: double.infinity, child: enter);
    }

    if (p.isLast) {
      final identify = FilledButton(
        style: solid,
        onPressed: p.busy ? null : () => p.onExit(OnboardingExit.identify),
        child: Text(context.tr('Identificarme con mi cédula')),
      );
      final register = OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: tall),
        onPressed: p.busy ? null : () => p.onExit(OnboardingExit.register),
        child: Text(context.tr('Soy nuevo, quiero registrarme')),
      );
      final explore = TextButton(
        onPressed: p.busy ? null : () => p.onExit(OnboardingExit.explore),
        child: Text(context.tr('Explorar primero')),
      );
      return wide
          ? Wrap(spacing: 12, runSpacing: 12, children: [identify, register, explore])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              identify, const SizedBox(height: 10), register, const SizedBox(height: 4), explore,
            ]);
    }

    final next = FilledButton(
      style: solid,
      onPressed: p.onNext,
      child: Text(context.tr(p.step == 0 ? 'Comenzar' : 'Siguiente')),
    );
    return Row(children: [
      if (p.step > 0) ...[
        if (wide)
          OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: tall), onPressed: p.onBack, child: Text(context.tr('Atrás')))
        else
          IconButton.outlined(
            tooltip: context.tr('Atrás'),
            style: IconButton.styleFrom(minimumSize: const Size(54, 54)),
            onPressed: p.onBack,
            icon: const Icon(Icons.chevron_left),
          ),
        const SizedBox(width: 10),
      ],
      if (wide) next else Expanded(child: next),
      if (wide) ...[
        const SizedBox(width: 8),
        TextButton(onPressed: p.onSkip, child: Text(context.tr('Omitir'))),
      ],
    ]);
  }
}
