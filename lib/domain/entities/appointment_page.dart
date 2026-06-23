import 'appointment.dart';

class AppointmentPage {
  final List<Appointment> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const AppointmentPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}
