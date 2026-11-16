import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../screens/app_settings_screen.dart';
import 'app_sidebar_item_config.dart';
import 'app_sidebar_panel.dart';

/// Accessible, animated left navigation drawer with keyboard & swipe support.
class AppSidebar extends StatefulWidget {
  final bool isOpen;
  final int currentTabIndex;
  final VoidCallback onClose;
  final ValueChanged<int> onNavigateToTab;
  final FocusNode? returnFocusNode;

  const AppSidebar({
    super.key,
    required this.isOpen,
    required this.currentTabIndex,
    required this.onClose,
    required this.onNavigateToTab,
    this.returnFocusNode,
  });

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
  late final Animation<Offset> _slide = Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  final FocusScopeNode _focusScopeNode = FocusScopeNode();

  @override
  void initState() { super.initState(); if (widget.isOpen) _controller.value = 1.0; }

  @override
  void didUpdateWidget(covariant AppSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen == oldWidget.isOpen) return;
    if (widget.isOpen) {
      _controller.forward();
      WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _focusScopeNode.requestFocus(); });
    } else {
      _controller.reverse();
      widget.returnFocusNode?.requestFocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusScopeNode.dispose();
    super.dispose();
  }

  void _handleSelectItem(AppSidebarItemConfig item) {
    widget.onClose();
    if (item.tabIndex != null) {
      widget.onNavigateToTab(item.tabIndex!);
    } else if (item.screenBuilder != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: item.screenBuilder!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isDismissed && !widget.isOpen) {
          return const SizedBox.shrink();
        }
        return CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.escape): widget.onClose},
          child: Semantics(
            scopesRoute: true,
            explicitChildNodes: true,
            label: context.tr('Menú de navegación'),
            child: AppSidebarPanel(
              controller: _controller,
              slide: _slide,
              focusScopeNode: _focusScopeNode,
              currentTabIndex: widget.currentTabIndex,
              onClose: widget.onClose,
              onSelectItem: _handleSelectItem,
              onOpenSettings: () {
                widget.onClose();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppSettingsScreen()));
              },
            ),
          ),
        );
      },
    );
  }
}
