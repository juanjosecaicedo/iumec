import 'package:material_ui/material_ui.dart';

/// Top-level destination indices hosted inside [NavigationShell].
///
/// Indices `0..4` correspond to the primary bottom bar / navigation rail items.
/// Indices `5..24` are top-level sidebar destinations rendered inside the shell
/// so they always keep the app navigation and sidebar without a back button.
abstract final class NavigationTabIndex {
  static const int home = 0;
  static const int churches = 1;
  static const int registration = 2;
  static const int appointments = 3;
  static const int attendance = 4;
  static const int volunteering = 5;
  static const int events = 6;
  static const int prayer = 7;
  static const int community = 8;
  static const int courses = 9;
  static const int digitalCard = 10;
  static const int offerings = 11;
  static const int smallGroups = 12;
  static const int worship = 13;
  static const int profile = 14;
  static const int reading = 15;
  static const int dailyChallenge = 16;
  static const int sermons = 17;
  static const int visits = 18;
  static const int testimonies = 19;
  static const int myDailyVerses = 20;
  static const int settings = 21;
  static const int chats = 22;
  static const int kids = 23;
  static const int purchases = 24;
}

/// Exposes [NavigationShell]'s tab switcher to descendant widgets.
class NavigationShellScope extends InheritedWidget {
  final ValueChanged<int> onNavigateToTab;

  const NavigationShellScope({
    super.key,
    required this.onNavigateToTab,
    required super.child,
  });

  static ValueChanged<int>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<NavigationShellScope>()
        ?.onNavigateToTab;
  }

  /// Navigates inside [NavigationShell] if available, otherwise pushes [fallback].
  static void openOrPush(
    BuildContext context, {
    required int tabIndex,
    required WidgetBuilder fallback,
  }) {
    final navigate = maybeOf(context);
    if (navigate != null) {
      navigate(tabIndex);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: fallback));
  }

  @override
  bool updateShouldNotify(NavigationShellScope oldWidget) =>
      onNavigateToTab != oldWidget.onNavigateToTab;
}
