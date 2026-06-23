import '../../domain/entities/appointment_page.dart';
import 'appointment_model.dart';

class AppointmentPageModel extends AppointmentPage {
  const AppointmentPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory AppointmentPageModel.fromJson(
    Map<String, dynamic> json, {
    required int memberId,
  }) {
    final data = json['data'] as List<dynamic>? ?? [];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    return AppointmentPageModel(
      items: data
          .map((e) => AppointmentModel.fromJson(
                e as Map<String, dynamic>,
                memberId: memberId,
              ))
          .toList(),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? 0,
    );
  }
}
