import 'package:material_ui/material_ui.dart';
import '../../../core/errors/failures.dart';
import '../../../core/l10n/app_strings.dart';

/// The API's message when there is one, a generic text otherwise.
String kidsErrorText(BuildContext context, Object error) =>
    error is Failure ? error.message : context.tr('Algo salió mal. Inténtalo de nuevo.');
