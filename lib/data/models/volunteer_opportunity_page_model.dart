import '../../domain/entities/volunteer_opportunity_page.dart';
import 'volunteer_opportunity_model.dart';

class VolunteerOpportunityPageModel extends VolunteerOpportunityPage {
  const VolunteerOpportunityPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
    required super.total,
  });

  factory VolunteerOpportunityPageModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>? ?? [];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    return VolunteerOpportunityPageModel(
      items: data
          .map(
            (e) => VolunteerOpportunityModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? 0,
    );
  }
}
