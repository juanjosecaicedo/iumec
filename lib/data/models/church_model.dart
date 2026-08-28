import '../../domain/entities/church.dart';
import 'church_service_model.dart';
import 'church_social_links_model.dart';

class ChurchModel extends Church {
  const ChurchModel({
    required super.id,
    required super.name,
    super.churchType,
    super.city,
    super.address,
    super.state,
    super.email,
    super.latitude,
    super.longitude,
    super.color,
    super.logoUrl,
    super.services,
    super.socialLinks,
  });

  factory ChurchModel.fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? {};
    final rawServices = attrs['services'] as List<dynamic>? ?? [];
    final rawMetaData = attrs['meta_data'] as Map<String, dynamic>?;

    String? logoUrl;
    final rawLogo = attrs['logo'];
    if (rawLogo is Map<String, dynamic>) {
      final data = rawLogo['data'];
      if (data is Map<String, dynamic>) {
        final logoAttrs = data['attributes'];
        if (logoAttrs is Map<String, dynamic>) {
          final url = logoAttrs['url'];
          if (url is String && url.isNotEmpty) {
            logoUrl = url;
          }
        }
      }
    }

    return ChurchModel(
      id: json['id'] as String,
      name: attrs['name'] as String? ?? 'Iglesia ${json['id']}',
      churchType: attrs['type'] as String? ?? 'church',
      city: attrs['city'] as String?,
      address: attrs['address'] as String?,
      state: attrs['state'] as String?,
      email: attrs['email'] as String?,
      latitude: attrs['latitude'] as String?,
      longitude: attrs['longitude'] as String?,
      color: attrs['color'] as String?,
      logoUrl: logoUrl,
      services: rawServices
          .map((s) => ChurchServiceModel.fromJson(s as Map<String, dynamic>))
          .toList(),
      socialLinks: rawMetaData != null
          ? ChurchSocialLinksModel.fromJson(rawMetaData)
          : const ChurchSocialLinksModel(),
    );
  }
}
