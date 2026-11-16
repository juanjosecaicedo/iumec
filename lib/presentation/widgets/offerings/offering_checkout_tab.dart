import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../design_system.dart';
import '../../providers/offerings_provider.dart';
import '../prayer_requests/prayer_empty_error_view.dart';

class OfferingCheckoutTab extends StatefulWidget {
  final int memberId;
  const OfferingCheckoutTab({super.key, required this.memberId});

  @override
  State<OfferingCheckoutTab> createState() => _OfferingCheckoutTabState();
}

class _OfferingCheckoutTabState extends State<OfferingCheckoutTab> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OfferingsProvider>().loadCategories(widget.memberId);
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(OfferingsProvider p) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final catId = _categoryId ?? p.categories.firstOrNull?.id;
    if (catId == null) return;
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final res = await p.checkout(
      memberId: widget.memberId,
      categoryId: catId,
      amount: amount,
      notes: _notesCtrl.text.trim(),
    );
    if (!mounted) return;
    if (res != null && res.checkoutUrl.isNotEmpty) {
      await openExternalUrl(res.checkoutUrl);
    } else if (p.actionError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(p.actionError!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OfferingsProvider>();
    if (p.loadingCategories) return const Center(child: CircularProgressIndicator());
    if (p.categoriesError != null) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: p.categoriesError!,
        actionLabel: 'Reintentar',
        onAction: () => p.loadCategories(widget.memberId),
      );
    }
    final selectedId = _categoryId ?? p.categories.firstOrNull?.id;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('Concepto'), style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in p.categories)
                  ChoiceChip(
                    label: Text(c.name),
                    selected: selectedId == c.id,
                    onSelected: (_) => setState(() => _categoryId = c.id),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: context.tr('Monto'), border: const OutlineInputBorder()),
              validator: (v) => ((double.tryParse(v?.trim() ?? '') ?? 0) <= 0) ? context.tr('Ingresa un monto válido') : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              decoration: InputDecoration(labelText: context.tr('Nota (opcional)'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: LuminaFaithDesignSystem.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: p.submitting || p.categories.isEmpty ? null : () => _submit(p),
              icon: const Icon(Icons.lock_outline),
              label: Text(context.tr('Continuar al pago seguro')),
            ),
          ],
        ),
      ),
    );
  }
}
