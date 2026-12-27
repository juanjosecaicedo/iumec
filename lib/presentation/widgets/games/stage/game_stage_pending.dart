import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/loadable.dart';
import '../../daily_challenge/challenge_message_view.dart';

/// A games' screen while its data arrives, or why it did not.
class GameStagePending extends StatelessWidget {
  final String title;
  final Loadable<Object?> data;
  final VoidCallback onRetry;

  const GameStagePending({super.key, required this.title, required this.data, required this.onRetry});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr(title))),
        body: data.loading || data.error == null
            ? const Center(child: CircularProgressIndicator())
            : ChallengeMessageView(
                icon: Icons.cloud_off_outlined,
                title: context.tr('No pudimos cargar esta sección'),
                message: data.error,
                onRetry: onRetry,
              ),
      );
}
