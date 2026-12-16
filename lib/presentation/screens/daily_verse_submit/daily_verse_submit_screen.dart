import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_assignment_provider.dart';
import '../../providers/daily_verse_submit_provider.dart';
import '../../widgets/daily_verse_submit/submit_layout.dart';
import '../../widgets/daily_verse_submit/submit_title.dart';
import 'daily_verse_submitted_screen.dart';

/// "Subir versículo": the three steps of the form. If the assignment stops
/// being the member's while they fill it in, the form closes and "Mis
/// publicaciones" tells them once.
class DailyVerseSubmitScreen extends StatefulWidget {
  const DailyVerseSubmitScreen({super.key});

  @override
  State<DailyVerseSubmitScreen> createState() => _DailyVerseSubmitScreenState();
}

class _DailyVerseSubmitScreenState extends State<DailyVerseSubmitScreen> {
  late final DailyVerseSubmitProvider _form = context.read<DailyVerseSubmitProvider>();
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _form.addListener(_onChange);
  }

  @override
  void dispose() {
    _form.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (_leaving || !mounted) return;
    final navigator = Navigator.of(context);
    if (_form.gone) {
      _leaving = true;
      context.read<DailyVerseAssignmentProvider>().markGone();
      navigator.pop();
    } else if (_form.sent != null) {
      _leaving = true;
      navigator.pushReplacement(MaterialPageRoute<void>(
        builder: (_) => DailyVerseSubmittedScreen(
          assignment: _form.assignment,
          config: _form.config,
          verse: _form.sent!,
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = context.select<DailyVerseSubmitProvider, int>((p) => p.step);
    return PopScope(
      // The system back goes to the previous step before leaving the form.
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _form.goTo(step - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          leading: IconButton(
            tooltip: context.tr('Cerrar'),
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const SubmitTitle(),
        ),
        body: const SubmitLayout(),
      ),
    );
  }
}
