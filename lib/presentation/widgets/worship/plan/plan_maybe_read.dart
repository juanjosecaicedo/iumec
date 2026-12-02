import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Reads a provider that may not be there (screens opened in isolation).
T? maybeProvide<T>(BuildContext context, {bool listen = false}) {
  try {
    return Provider.of<T>(context, listen: listen);
  } on ProviderNotFoundException {
    return null;
  }
}
