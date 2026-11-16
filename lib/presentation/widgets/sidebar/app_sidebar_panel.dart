import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_sidebar_theme.dart';
import 'app_sidebar_content.dart';
import 'app_sidebar_item_config.dart';

/// Animated scrim + sliding drawer panel with swipe-to-close support.
class AppSidebarPanel extends StatefulWidget {
  final AnimationController controller;
  final Animation<Offset> slide;
  final FocusScopeNode focusScopeNode;
  final int currentTabIndex;
  final VoidCallback onClose;
  final ValueChanged<AppSidebarItemConfig> onSelectItem;
  final VoidCallback onOpenSettings;

  const AppSidebarPanel({
    super.key,
    required this.controller,
    required this.slide,
    required this.focusScopeNode,
    required this.currentTabIndex,
    required this.onClose,
    required this.onSelectItem,
    required this.onOpenSettings,
  });

  @override
  State<AppSidebarPanel> createState() => _AppSidebarPanelState();
}

class _AppSidebarPanelState extends State<AppSidebarPanel> {
  double _dragDelta = 0;

  @override
  Widget build(BuildContext context) {
    final sidebarTheme = AppSidebarTheme.of(context);
    final drawerWidth =
        (MediaQuery.sizeOf(context).width * 0.80).clamp(0.0, 320.0);

    return Stack(
      children: [
        GestureDetector(
          onTap: widget.onClose,
          child: FadeTransition(
            opacity: widget.controller,
            child: Container(color: sidebarTheme.scrim),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SlideTransition(
            position: widget.slide,
            child: GestureDetector(
              onHorizontalDragUpdate: (d) => _dragDelta += d.delta.dx,
              onHorizontalDragEnd: (d) {
                if (_dragDelta < -50 || (d.primaryVelocity ?? 0) < -300) {
                  widget.onClose();
                }
                _dragDelta = 0;
              },
              child: FocusScope(
                node: widget.focusScopeNode,
                autofocus: true,
                child: Material(
                  color: sidebarTheme.background,
                  elevation: 12,
                  child: SizedBox(
                    width: drawerWidth,
                    height: double.infinity,
                    child: SafeArea(
                      child: AppSidebarContent(
                        currentTabIndex: widget.currentTabIndex,
                        onClose: widget.onClose,
                        onSelectItem: widget.onSelectItem,
                        onOpenSettings: widget.onOpenSettings,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
