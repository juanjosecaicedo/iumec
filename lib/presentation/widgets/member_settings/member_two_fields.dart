import 'package:material_ui/material_ui.dart';

/// Two fields side by side, or one under the other when there is no room.
class MemberTwoFields extends StatelessWidget {
  final Widget first;
  final Widget second;

  const MemberTwoFields({super.key, required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 300) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 12), second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 12),
          Expanded(child: second),
        ],
      );
    });
  }
}
