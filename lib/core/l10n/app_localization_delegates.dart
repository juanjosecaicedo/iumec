import 'package:material_ui/material_ui.dart';

/// Keep Flutter's Material localizations available alongside `material_ui`.
final List<LocalizationsDelegate<dynamic>> appLocalizationDelegates = [
  ...GlobalMaterialLocalizations.delegates,
  GlobalMaterialLocalizations.delegate,
];
