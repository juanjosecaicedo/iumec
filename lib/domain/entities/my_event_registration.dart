import 'package:intl/intl.dart';
import 'public_event.dart';
import 'public_registration_response.dart';

class MyEventRegistration {
  final int id;
  final int eventId;
  final int churchId;
  final String churchName;
  final int memberId;
  final String registrantName;
  final String registrantEmail;
  final String registrantPhone;
  final String documentNumber;
  final String eventTitle;
  final String? eventImageUrl;
  final String registrationCode;
  final String status;
  final String paymentStatus;
  final double totalPrice;
  final double amountPaid;
  final DateTime registeredAt;
  final DateTime? checkedInAt;

  MyEventRegistration({
    required this.id,
    required this.eventId,
    required this.churchId,
    required this.churchName,
    required this.memberId,
    required this.registrantName,
    required this.registrantEmail,
    required this.registrantPhone,
    required this.documentNumber,
    required this.eventTitle,
    this.eventImageUrl,
    required this.registrationCode,
    required this.status,
    required this.paymentStatus,
    required this.totalPrice,
    required this.amountPaid,
    required this.registeredAt,
    this.checkedInAt,
  });

  factory MyEventRegistration.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['data']?['id'] ?? '0';
    final attrs = (json['attributes'] is Map)
        ? json['attributes'] as Map<String, dynamic>
        : ((json['data']?['attributes'] is Map)
            ? json['data']['attributes'] as Map<String, dynamic>
            : json);

    final churchData = attrs['church']?['data'] as Map<String, dynamic>?;
    final churchName = churchData?['name']?.toString() ??
        attrs['church_name']?.toString() ??
        'IUMEC';

    final memberData = attrs['member']?['data'] as Map<String, dynamic>?;
    final memberFirstName = memberData?['first_name']?.toString() ?? '';
    final memberLastName = memberData?['last_name']?.toString() ?? '';
    final memberFullName = '$memberFirstName $memberLastName'.trim();

    final registrantName = memberFullName.isNotEmpty
        ? memberFullName
        : (attrs['guest_name']?.toString() ?? 'Inscripto');

    final registrantEmail = memberData?['email']?.toString() ??
        attrs['guest_email']?.toString() ??
        '';

    final registrantPhone = memberData?['phone']?.toString() ??
        attrs['guest_phone']?.toString() ??
        '';

    final docNum = memberData?['document_number']?.toString() ??
        attrs['guest_document_id']?.toString() ??
        '';

    final eventData = attrs['event']?['data'] as Map<String, dynamic>?;
    final eventTitle = eventData?['title']?.toString() ??
        attrs['event_title']?.toString() ??
        attrs['title']?.toString() ??
        'Evento #${attrs['event_id'] ?? ''}';

    final eventImage = eventData?['image_url']?.toString() ??
        attrs['image_url']?.toString();

    DateTime parseDate(dynamic raw) {
      if (raw == null) return DateTime.now();
      return DateTime.tryParse(raw.toString()) ?? DateTime.now();
    }

    return MyEventRegistration(
      id: int.tryParse(rawId.toString()) ?? 0,
      eventId: int.tryParse(attrs['event_id']?.toString() ?? '0') ?? 0,
      churchId: int.tryParse(attrs['church_id']?.toString() ?? '0') ?? 0,
      churchName: churchName,
      memberId: int.tryParse(attrs['member_id']?.toString() ?? '0') ?? 0,
      registrantName: registrantName,
      registrantEmail: registrantEmail,
      registrantPhone: registrantPhone,
      documentNumber: docNum,
      eventTitle: eventTitle,
      eventImageUrl: eventImage,
      registrationCode: attrs['registration_code']?.toString() ?? 'REG-EVT',
      status: attrs['status']?.toString() ?? 'confirmed',
      paymentStatus: attrs['payment_status']?.toString() ?? 'pending',
      totalPrice:
          double.tryParse(attrs['total_price']?.toString() ?? '0') ?? 0.0,
      amountPaid:
          double.tryParse(attrs['amount_paid']?.toString() ?? '0') ?? 0.0,
      registeredAt: parseDate(attrs['registered_at'] ?? attrs['created_at']),
      checkedInAt: attrs['checked_in_at'] != null
          ? parseDate(attrs['checked_in_at'])
          : null,
    );
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'attended':
      case 'asistio':
        return 'Asistió';
      case 'confirmed':
      case 'confirmado':
        return 'Confirmado';
      case 'pending':
      case 'pendiente':
        return 'Pendiente';
      case 'cancelled':
      case 'cancelado':
        return 'Cancelado';
      default:
        return status;
    }
  }

  String get formattedRegisteredAt =>
      DateFormat("d 'de' MMMM yyyy, hh:mm a", 'es_CO').format(registeredAt);

  String get formattedTotalPrice {
    if (totalPrice <= 0) return 'Gratis';
    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formatter.format(totalPrice);
  }

  PublicRegistrationResponse toPublicRegistrationResponse() {
    return PublicRegistrationResponse(
      id: id,
      registrationCode: registrationCode,
      status: status,
      paymentStatus: paymentStatus,
      totalPrice: totalPrice,
      amountPaid: amountPaid,
      registeredAt: registeredAt,
      registrantName: registrantName,
      registrantEmail: registrantEmail,
    );
  }

  PublicEvent toPublicEvent() {
    return PublicEvent(
      id: eventId,
      title: eventTitle,
      description: null,
      category: null,
      startDate: registeredAt,
      endDate: registeredAt,
      status: 'active',
      location: churchName,
      locationType: 'in_person',
      meetingLink: null,
      targetAudience: 'general',
      isPaid: totalPrice > 0,
      price: totalPrice,
      currency: 'COP',
      requiresRegistration: true,
      maxCapacity: null,
      registrationStartDate: null,
      registrationEndDate: null,
      allowGuestRegistration: true,
      isPublic: true,
      registeredCount: 0,
      availableSpots: null,
      isFull: false,
      isRegistrationOpen: true,
      church: {'name': churchName},
      imageUrl: eventImageUrl,
    );
  }
}
