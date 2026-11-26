import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Scrollable column for the sign-in forms, narrow on wide screens.
class LoginScrollArea extends StatelessWidget {
  final Widget child;

  const LoginScrollArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: LuminaFaithDesignSystem.getPageMargin(context),
          vertical: 12,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 420 : double.infinity,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
