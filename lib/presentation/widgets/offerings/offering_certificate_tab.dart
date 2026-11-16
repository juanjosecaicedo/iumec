import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/offerings_provider.dart';

class OfferingCertificateTab extends StatefulWidget {
  final int memberId;
  const OfferingCertificateTab({super.key, required this.memberId});

  @override
  State<OfferingCertificateTab> createState() => _OfferingCertificateTabState();
}

class _OfferingCertificateTabState extends State<OfferingCertificateTab> {
  late int _year;

  @override
  void initState() {
    super.initState();
    _year = DateTime.now().year;
  }

  Future<void> _request(OfferingsProvider p) async {
    final res = await p.requestCertificate(
      memberId: widget.memberId,
      year: _year,
    );
    if (!mounted) return;
    if (res == null && p.actionError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(p.actionError!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OfferingsProvider>();
    final cs = Theme.of(context).colorScheme;
    final currentYear = DateTime.now().year;
    final years = [for (var i = 0; i < 5; i++) currentYear - i];
    final res = p.lastCertResult;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(
                'Por tu privacidad, el certificado anual se envía directamente a tu correo o WhatsApp registrado.'),
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Text(context.tr('Año'), style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final y in years)
                ChoiceChip(
                  label: Text('$y'),
                  selected: _year == y,
                  onSelected: (_) => setState(() => _year = y),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: LuminaFaithDesignSystem.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: p.submitting ? null : () => _request(p),
            icon: const Icon(Icons.mark_email_read_outlined),
            label: Text(context.tr('Solicitar Certificado')),
          ),
          if (res != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    res.message.isNotEmpty ? res.message : context.tr('Certificado enviado'),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: LuminaFaithDesignSystem.primary),
                  ),
                  if (res.sentToEmail != null) Text('Email: ${res.sentToEmail}'),
                  if (res.sentToWhatsapp != null) Text('WhatsApp: ${res.sentToWhatsapp}'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
