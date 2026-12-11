import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/loadable.dart';
import '../adaptive/challenge_breakpoints.dart';
import '../challenge_message_view.dart';
import '../motion/challenge_fade_in.dart';

/// Spinner, error with retry, or the content of a game screen, inside a
/// pull-to-refresh list, at a reading width on tablets and computers.
class ChallengeAsyncBody<T> extends StatelessWidget {
  final Loadable<T> data;
  final Future<void> Function() onRefresh;
  final List<Widget> Function(T value) builder;

  /// How wide the content gets on tablets and computers.
  final double maxWidth;

  const ChallengeAsyncBody({
    super.key,
    required this.data,
    required this.onRefresh,
    required this.builder,
    this.maxWidth = ChallengeBreakpoints.readable,
  });

  @override
  Widget build(BuildContext context) {
    final value = data.value;
    final List<Widget> children;

    if (value != null) {
      children = staggered(builder(value));
    } else if (data.loading) {
      children = const [Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))];
    } else {
      children = [
        ChallengeMessageView(
          icon: Icons.cloud_off_outlined,
          title: context.tr('No pudimos cargar esta sección'),
          message: data.error,
          onRetry: onRefresh,
        ),
      ];
    }

    return ChallengeReadable(
      maxWidth: maxWidth,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: children,
        ),
      ),
    );
  }
}
