import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Explains the shared library, right under the filters.
class SharedSongsHelp extends StatelessWidget {
  const SharedSongsHelp({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          context.tr(
            'Canciones que otras iglesias compartieron. Cópialas a tu '
            'biblioteca para usarlas en tus servicios.',
          ),
          style: TextStyle(
            fontSize: 13,
            height: 18 / 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
