import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// The home's parts in one column, or in two when there is room: the verse,
/// the community and the news on the left, the rest beside them.
class HomeLayout extends StatelessWidget {
  /// From here the two columns fit.
  static const twoColumns = 780.0;
  static const _postWidth = 520.0;
  static const _asideWidth = 340.0;

  /// Over everything, from side to side.
  final Widget top;
  final Widget verse;

  /// Right before the news.
  final Widget community;
  final Widget news;

  /// What goes before the verse on a phone, and after it.
  final List<Widget> before;
  final List<Widget> after;
  final Widget admin;
  final Widget footer;

  const HomeLayout({
    super.key,
    required this.top,
    required this.verse,
    required this.community,
    required this.news,
    required this.before,
    required this.after,
    required this.admin,
    required this.footer,
  });

  Widget _column(List<Widget> children) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final margin = LuminaFaithDesignSystem.getPageMargin(context);
      Widget inset(Widget child) => Padding(
        padding: EdgeInsets.symmetric(horizontal: margin),
        child: child,
      );
      if (constraints.maxWidth < twoColumns) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            // The news go from side to side: their pictures fill the screen.
            child: _column([
              inset(_column([top, ...before, verse, ...after, admin, community])),
              news,
              inset(footer),
            ]),
          ),
        );
      }
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _postWidth + _asideWidth + 40 + 2 * 48),
          child: inset(
            _column([
              top,
              admin,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _column([verse, community, news])),
                  const SizedBox(width: 40),
                  SizedBox(width: _asideWidth, child: _column([...before, ...after, footer])),
                ],
              ),
            ]),
          ),
        ),
      );
    },
  );
}
