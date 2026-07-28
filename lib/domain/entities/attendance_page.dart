import 'attendance.dart';

class AttendancePage {
  final List<Attendance> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const AttendancePage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}
