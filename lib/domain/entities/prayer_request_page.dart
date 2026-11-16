import 'prayer_request.dart';

class PrayerRequestPage {
  final List<PrayerRequest> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const PrayerRequestPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}
