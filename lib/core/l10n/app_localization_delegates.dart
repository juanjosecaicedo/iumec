import 'package:flutter_localizations/flutter_localizations.dart' as classic;
import 'package:material_ui/material_ui.dart';

/// The app is built with `material_ui`, but some packages (the upgrade dialog
/// from `upgrader`) still use Flutter's own Material library, which looks up
/// its own localizations and fails without them.
final List<LocalizationsDelegate<dynamic>> appLocalizationDelegates = [
  ...GlobalMaterialLocalizations.delegates,
  classic.GlobalMaterialLocalizations.delegate,
];
