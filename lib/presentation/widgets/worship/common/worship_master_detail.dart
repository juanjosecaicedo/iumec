import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'worship_responsive.dart';

/// List and detail side by side on wide screens (tablets in landscape,
/// desktop): the list keeps a fixed width and the detail fills the rest.
///
/// The detail runs in its own [Navigator], so its app bar has no back arrow
/// (closing it would leave the module) and what it opens stays in its pane.
class WorshipMasterDetail extends StatelessWidget {
  final Widget master;

  /// The open item, or null to show [emptyText].
  final Widget? detail;

  /// Changes when another item opens, so the detail starts fresh.
  final Key? detailKey;
  final IconData emptyIcon;
  final String emptyText;

  const WorshipMasterDetail({
    super.key,
    required this.master,
    required this.detail,
    this.detailKey,
    required this.emptyIcon,
    required this.emptyText,
  });

  /// Whether a pane of [width] is wide enough for list and detail together.
  static bool fits(double width) => width >= WorshipWidths.masterDetail;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final detail = this.detail;
    return Row(
      children: [
        SizedBox(width: WorshipWidths.masterPane, child: master),
        VerticalDivider(width: 1, thickness: 1, color: cs.outlineVariant),
        Expanded(
          child: detail == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(emptyIcon, size: 48, color: cs.onSurfaceVariant),
                      const SizedBox(height: 12),
                      Text(
                        context.tr(emptyText),
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                )
              : Navigator(
                  key: detailKey,
                  onGenerateRoute: (_) =>
                      MaterialPageRoute<void>(builder: (_) => detail),
                ),
        ),
      ],
    );
  }
}
