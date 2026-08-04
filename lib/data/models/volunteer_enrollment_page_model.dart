import '../../domain/entities/volunteer_enrollment_page.dart';
import 'volunteer_enrollment_model.dart';

class VolunteerEnrollmentPageModel extends VolunteerEnrollmentPage {
  const VolunteerEnrollmentPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory VolunteerEnrollmentPageModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>? ?? [];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    return VolunteerEnrollmentPageModel(
      items: data
          .map(
            (e) => VolunteerEnrollmentModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? 0,
    );
  }
}
