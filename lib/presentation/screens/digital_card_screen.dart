import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/digital_card_provider.dart';
import '../providers/member_session_provider.dart';
import '../widgets/digital_card/digital_card_view.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';

class DigitalCardScreen extends StatefulWidget {
  const DigitalCardScreen({super.key});

  @override
  State<DigitalCardScreen> createState() => _DigitalCardScreenState();
}

class _DigitalCardScreenState extends State<DigitalCardScreen> {
  DigitalCardProvider? _provider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final memberId = context.read<MemberSessionProvider>().profile!.id;
      _provider = context.read<DigitalCardProvider>()..load(memberId);
    });
  }

  @override
  void dispose() {
    _provider?.stopAutoRefresh();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    final p = context.watch<DigitalCardProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Carnet Digital')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: context.tr('Actualizar QR'),
            onPressed: () => p.load(memberId),
          ),
        ],
      ),
      body: p.loading && p.card == null
          ? const Center(child: CircularProgressIndicator())
          : p.error != null && p.card == null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.error!,
                  actionLabel: 'Reintentar',
                  onAction: () => p.load(memberId),
                )
              : p.card == null
                  ? const SizedBox.shrink()
                  : DigitalCardView(
                      card: p.card!,
                      secondsRemaining: p.secondsRemaining,
                    ),
    );
  }
}
