import 'package:material_ui/material_ui.dart';

/// Back leaves the screen, or returns to the document step when there is
/// nowhere to go back to.
PreferredSizeWidget buildMemberCodeAppBar(
  BuildContext context,
  VoidCallback onCancelCode,
) {
  return AppBar(
    backgroundColor: Colors.transparent,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => Navigator.of(context).canPop()
          ? Navigator.of(context).maybePop()
          : onCancelCode(),
    ),
  );
}
