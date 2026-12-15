import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../domain/entities/church.dart';
import 'church_labels.dart';

/// Share, email and copy actions for a church.
abstract final class ChurchShare {
  static Future<void> share(BuildContext context, Church church) {
    final lines = [
      church.name,
      ChurchLabels.address(context, church),
      if (church.services.isNotEmpty) ChurchLabels.week(context, church.services, max: 7),
      _mapsUrl(context, church),
    ];
    return SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  static Future<void> email(String address) => openExternalUrl('mailto:${address.trim()}');

  static Future<void> copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('Copiado al portapapeles'))),
    );
  }

  static String _mapsUrl(BuildContext context, Church church) {
    final p = church.point;
    final query = p != null
        ? '${p.latitude},${p.longitude}'
        : '${church.name}, ${ChurchLabels.address(context, church)}';
    return 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}';
  }
}
