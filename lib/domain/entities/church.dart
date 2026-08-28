import 'church_service.dart';
import 'church_social_links.dart';

class Church {
  final String id;
  final String name;
  final String churchType; // 'church', 'child_church', 'preaching_point'
  final String? city;
  final String? address;
  final String? state;
  final String? email;
  final String? latitude;
  final String? longitude;
  final String? color;
  final String? logoUrl;
  final List<ChurchService> services;
  final ChurchSocialLinks socialLinks;

  const Church({
    required this.id,
    required this.name,
    this.churchType = 'church',
    this.city,
    this.address,
    this.state,
    this.email,
    this.latitude,
    this.longitude,
    this.color,
    this.logoUrl,
    this.services = const [],
    this.socialLinks = const ChurchSocialLinks(),
  });

  String get typeLabel {
    switch (churchType) {
      case 'child_church':
        return 'Congregación';
      case 'preaching_point':
        return 'Punto de predicación';
      default:
        return 'Iglesia';
    }
  }
}
