import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'birthday_cake_badge.dart';
import 'confetti_burst.dart';

/// The full-screen greeting shown the first time the member opens the app on
/// their birthday, with confetti across the whole screen.
class BirthdayCelebrationScreen extends StatefulWidget {
  final String firstName;
  final String? churchName;

  const BirthdayCelebrationScreen({super.key, required this.firstName, required this.churchName});

  @override
  State<BirthdayCelebrationScreen> createState() => _BirthdayCelebrationScreenState();
}

class _BirthdayCelebrationScreenState extends State<BirthdayCelebrationScreen> {
  int _play = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ink = cs.onInverseSurface;
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    final date = DateFormat.MMMMd(lang).format(DateTime.now()).toUpperCase();
    final church = widget.churchName ?? context.tr('tu iglesia');

    return Scaffold(
      backgroundColor: cs.inverseSurface,
      body: Stack(children: [
        Positioned.fill(
          child: ConfettiBurst(colors: birthdayConfettiColors(cs), count: 60, duration: const Duration(seconds: 9), playKey: _play),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.readable),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const BirthdayCakeBadge(size: 112),
                  const SizedBox(height: 20),
                  Text('$date · ${context.tr('HOY ES TU DÍA')}', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: cs.inversePrimary)),
                  const SizedBox(height: 14),
                  Semantics(
                    header: true,
                    child: Text('${context.tr('¡Feliz cumpleaños')}, ${widget.firstName}!', textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 36, height: 1.15, fontWeight: FontWeight.w700, color: ink)),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${context.tr('Toda la familia de')} $church ${context.tr('celebra tu vida y da gracias a Dios por ti.')}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, height: 1.5, color: ink.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(context.tr('¡Gracias, Señor!')),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: ink.withValues(alpha: 0.85)),
                    onPressed: () => setState(() => _play++),
                    child: Text(context.tr('Otra vez el confeti')),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
