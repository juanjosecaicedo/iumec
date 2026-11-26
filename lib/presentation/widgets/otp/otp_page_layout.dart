import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Content on top and actions at the bottom; scrolls when the keyboard
/// leaves no room for both.
class OtpPageLayout extends StatelessWidget {
  final List<Widget> children;
  final List<Widget> footer;

  const OtpPageLayout({
    super.key,
    required this.children,
    required this.footer,
  });

  Widget _column(List<Widget> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: items,
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  LuminaFaithDesignSystem.spaceMd,
                  12,
                  LuminaFaithDesignSystem.spaceMd,
                  LuminaFaithDesignSystem.spaceMd,
                ),
                sliver: SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _column(children),
                      const SizedBox(height: LuminaFaithDesignSystem.spaceMd),
                      const Spacer(),
                      _column(footer),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
