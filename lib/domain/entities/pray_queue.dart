import 'prayer_request.dart';

/// The requests a member has not prayed for yet, urgent ones first.
class PrayQueue {
  final List<PrayerRequest> items;
  final int total;
  final int urgent;

  const PrayQueue({this.items = const [], this.total = 0, this.urgent = 0});
}
