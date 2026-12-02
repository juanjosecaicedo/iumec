import '../../domain/entities/worship_ability.dart';

class WorshipAccessModel {
  static WorshipAccessInfo fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final raw = data['abilities'];
    return WorshipAccessInfo(
      hasAccess: data['has_access'] == true,
      abilities: {
        if (raw is List)
          for (final v in raw)
            if (WorshipAbility.fromValue('$v') != null)
              WorshipAbility.fromValue('$v')!,
      },
    );
  }
}
