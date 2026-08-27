import 'package:intl/intl.dart';

class PublicEvent {
  final int id;
  final String title;
  final String? description;
  final String? category;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;
  final String? location;
  final String locationType; // 'in_person', 'online', 'hybrid'
  final String? meetingLink;
  final String
  targetAudience; // 'general', 'youth', 'kids', 'men', 'women', etc.

  // Precio y Registro
  final bool isPaid;
  final double price;
  final String? currency;
  final bool requiresRegistration;
  final int? maxCapacity;
  final DateTime? registrationStartDate;
  final DateTime? registrationEndDate;
  final bool allowGuestRegistration;
  final bool isPublic;

  // Estadísticas calculadas devueltas por la API
  final int registeredCount;
  final int? availableSpots;
  final bool isFull;
  final bool isRegistrationOpen;

  // Relaciones
  final Map<String, dynamic>? church;
  final String? imageUrl;

  PublicEvent({
    required this.id,
    required this.title,
    this.description,
    this.category,
    required this.startDate,
    this.endDate,
    required this.status,
    this.location,
    required this.locationType,
    this.meetingLink,
    required this.targetAudience,
    required this.isPaid,
    required this.price,
    this.currency,
    required this.requiresRegistration,
    this.maxCapacity,
    this.registrationStartDate,
    this.registrationEndDate,
    required this.allowGuestRegistration,
    required this.isPublic,
    required this.registeredCount,
    this.availableSpots,
    required this.isFull,
    required this.isRegistrationOpen,
    this.church,
    this.imageUrl,
  });

  factory PublicEvent.fromJson(Map<String, dynamic> json) {
    final attributes = (json['attributes'] is Map)
        ? json['attributes'] as Map<String, dynamic>
        : json;
    final relationships = (json['relationships'] is Map)
        ? json['relationships'] as Map<String, dynamic>
        : {};

    DateTime parseDate(dynamic raw) {
      if (raw == null) return DateTime.now();
      return DateTime.tryParse(raw.toString()) ?? DateTime.now();
    }

    DateTime? parseOptionalDate(dynamic raw) {
      if (raw == null) return null;
      return DateTime.tryParse(raw.toString());
    }

    Map<String, dynamic>? churchData;
    if (attributes['church'] is Map) {
      churchData = attributes['church'] as Map<String, dynamic>;
    } else if (relationships['church']?['data'] is Map) {
      churchData = relationships['church']['data'] as Map<String, dynamic>;
    }

    String? extractImageUrl() {
      final fileMap = attributes['file'];
      if (fileMap is Map) {
        final fileData = fileMap['data'];
        if (fileData is Map) {
          final fileAttrs = fileData['attributes'];
          if (fileAttrs is Map && fileAttrs['url'] != null) {
            return fileAttrs['url'].toString();
          }
          if (fileData['url'] != null) {
            return fileData['url'].toString();
          }
        }
        if (fileMap['url'] != null) {
          return fileMap['url'].toString();
        }
      }

      final imageMap = attributes['image'];
      if (imageMap is Map) {
        final imageData = imageMap['data'];
        if (imageData is Map) {
          final imageAttrs = imageData['attributes'];
          if (imageAttrs is Map && imageAttrs['url'] != null) {
            return imageAttrs['url'].toString();
          }
          if (imageData['url'] != null) {
            return imageData['url'].toString();
          }
        }
        if (imageMap['url'] != null) {
          return imageMap['url'].toString();
        }
      }

      if (attributes['file_url'] != null) {
        return attributes['file_url'].toString();
      }
      if (attributes['image_url'] != null) {
        return attributes['image_url'].toString();
      }
      return null;
    }

    return PublicEvent(
      id: int.parse(
        json['id']?.toString() ?? attributes['id']?.toString() ?? '0',
      ),
      title: attributes['title']?.toString() ?? '',
      description: attributes['description']?.toString(),
      category: attributes['category']?.toString(),
      startDate: parseDate(attributes['start_date']),
      endDate: parseOptionalDate(attributes['end_date']),
      status: attributes['status']?.toString() ?? 'active',
      location: attributes['location']?.toString(),
      locationType: attributes['location_type']?.toString() ?? 'in_person',
      meetingLink: attributes['meeting_link']?.toString(),
      targetAudience: attributes['target_audience']?.toString() ?? 'general',
      isPaid: attributes['is_paid'] == true || attributes['is_paid'] == 1,
      price: double.tryParse(attributes['price']?.toString() ?? '0') ?? 0.0,
      currency: attributes['currency']?.toString() ?? 'COP',
      requiresRegistration:
          attributes['requires_registration'] == true ||
          attributes['requires_registration'] == 1,
      maxCapacity: attributes['max_capacity'] != null
          ? int.tryParse(attributes['max_capacity'].toString())
          : null,
      registrationStartDate: parseOptionalDate(
        attributes['registration_start_date'],
      ),
      registrationEndDate: parseOptionalDate(
        attributes['registration_end_date'],
      ),
      allowGuestRegistration: attributes['allow_guest_registration'] != false,
      isPublic: attributes['is_public'] != false,
      registeredCount:
          int.tryParse(attributes['registered_count']?.toString() ?? '0') ?? 0,
      availableSpots: attributes['available_spots'] != null
          ? int.tryParse(attributes['available_spots'].toString())
          : null,
      isFull: attributes['is_full'] == true || attributes['is_full'] == 1,
      isRegistrationOpen:
          attributes['is_registration_open'] == true ||
          attributes['is_registration_open'] == 1,
      church: churchData,
      imageUrl: extractImageUrl(),
    );
  }

  // Visual Helper Getters
  String get shortMonth {
    final months = [
      'ENE',
      'FEB',
      'MAR',
      'ABR',
      'MAY',
      'JUN',
      'JUL',
      'AGO',
      'SEP',
      'OCT',
      'NOV',
      'DIC',
    ];
    return months[startDate.month - 1];
  }

  String get dayNumber => startDate.day.toString().padLeft(2, '0');

  String get formattedStartDate =>
      DateFormat("d 'de' MMMM, hh:mm a", 'es_CO').format(startDate);

  String get formattedTime => DateFormat('hh:mm a', 'es_CO').format(startDate);

  String get formattedPrice {
    if (!isPaid || price <= 0) return 'Gratis';
    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return '${formatter.format(price)} ${currency ?? 'COP'}';
  }

  String get modalityLabel {
    switch (locationType) {
      case 'online':
        return 'Virtual';
      case 'hybrid':
        return 'Híbrido';
      case 'in_person':
      default:
        return 'Presencial';
    }
  }

  String get churchName {
    if (church != null) {
      return church!['name']?.toString() ??
          church!['title']?.toString() ??
          'Iglesia IUMEC';
    }
    return 'Iglesia IUMEC';
  }

  double get capacityPercentage {
    if (maxCapacity == null || maxCapacity! <= 0) return 0.0;
    return (registeredCount / maxCapacity!).clamp(0.0, 1.0);
  }
}
