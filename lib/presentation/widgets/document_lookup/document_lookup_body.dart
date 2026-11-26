import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'document_lookup_card.dart';
import 'document_lookup_header.dart';

class DocumentLookupBody extends StatelessWidget {
  final String title;
  final String subtitle;
  final TextEditingController controller;
  final bool isLoading;
  final bool rateLimited;
  final int cooldownSeconds;
  final String? error;
  final VoidCallback onSubmit;

  /// Replaces the document card while a code is expected.
  final Widget? codeStep;

  const DocumentLookupBody({
    super.key,
    required this.title,
    required this.subtitle,
    required this.controller,
    required this.isLoading,
    required this.rateLimited,
    required this.cooldownSeconds,
    required this.error,
    required this.onSubmit,
    this.codeStep,
  });

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final isWide = MediaQuery.of(context).size.width > 600;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: margin, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 420 : double.infinity,
            ),
            child: Column(
              children: [
                DocumentLookupHeader(title: title, subtitle: subtitle),
                const SizedBox(height: 24),
                codeStep ?? DocumentLookupCard(
                  controller: controller,
                  isLoading: isLoading,
                  rateLimited: rateLimited,
                  cooldownSeconds: cooldownSeconds,
                  error: error,
                  onSubmit: onSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
