import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/kids_checkin_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/kids/kid_age_text.dart';
import '../../widgets/kids/kids_error_text.dart';

/// Pick the service and the children; the app then shows the QR and the pickup code.
class KidsPrecheckinScreen extends StatefulWidget {
  final int memberId;
  const KidsPrecheckinScreen({super.key, required this.memberId});

  @override
  State<KidsPrecheckinScreen> createState() => _KidsPrecheckinScreenState();
}

class _KidsPrecheckinScreenState extends State<KidsPrecheckinScreen> {
  int? _serviceId;
  final Set<int> _children = {};
  bool _sending = false;

  Future<void> _submit() async {
    if (_serviceId == null || _children.isEmpty) return;
    setState(() => _sending = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<KidsCheckinProvider>().preCheckin(widget.memberId, _serviceId!, _children.toList());
      navigator.pop();
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(kidsErrorText(context, e))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KidsCheckinProvider>();
    final services = provider.services.services;
    _serviceId ??= services.isEmpty ? null : services.first.id;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Pre-check-in'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ChallengeReadable(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(context.tr('Servicio'), style: text.titleSmall),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in services)
                  ChoiceChip(
                    selected: _serviceId == s.id,
                    onSelected: (_) => setState(() => _serviceId = s.id),
                    label: Text('${s.name} · ${s.startTime.length >= 5 ? s.startTime.substring(0, 5) : s.startTime}'),
                  ),
              ]),
              const SizedBox(height: 16),
              Text(context.tr('¿Quiénes vienen hoy?'), style: text.titleSmall),
              for (final child in provider.family?.children ?? const [])
                CheckboxListTile(
                  value: _children.contains(child.id),
                  onChanged: (v) => setState(() => v == true ? _children.add(child.id) : _children.remove(child.id)),
                  title: Text(child.fullName),
                  subtitle: Text([kidAgeText(context, child.ageMonths), if (child.suggestedRoom != null) child.suggestedRoom!].join(' · ')),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _sending || _serviceId == null || _children.isEmpty ? null : _submit,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: Text(context.tr('Generar código QR')),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
