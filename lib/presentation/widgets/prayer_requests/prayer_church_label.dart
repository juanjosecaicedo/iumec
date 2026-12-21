import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/prayer_request.dart';
import '../../providers/prayer_wall_provider.dart';

/// The request's church, shown only when the wall includes other churches.
class PrayerChurchLabel extends StatelessWidget {
  final PrayerRequest request;
  const PrayerChurchLabel({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final church = request.churchName?.trim() ?? '';
    final crossChurch = sl.isRegistered<PrayerWallProvider>() && sl<PrayerWallProvider>().settings.crossChurch;
    if (church.isEmpty || !crossChurch) {
      return const SizedBox.shrink();
    }
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(Icons.church_outlined, size: 13, color: cs.onSurfaceVariant),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              church,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
