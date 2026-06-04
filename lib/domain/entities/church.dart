import 'church_service.dart';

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
  final List<ChurchService> services;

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
    this.services = const [],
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
