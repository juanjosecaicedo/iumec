import 'package:intl/intl.dart';

class PublicRegistrationResponse {
  final int id;
  final String registrationCode; // Ej: REG-EVT-X8K9L2
  final String status;
  final String paymentStatus;
  final double totalPrice;
  final double amountPaid;
  final DateTime registeredAt;
  final String? registrantName;
  final String? registrantEmail;

  PublicRegistrationResponse({
    required this.id,
    required this.registrationCode,
    required this.status,
    required this.paymentStatus,
    required this.totalPrice,
    required this.amountPaid,
    required this.registeredAt,
    this.registrantName,
    this.registrantEmail,
  });

  factory PublicRegistrationResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> data = json;

    if (json['data'] is Map<String, dynamic>) {
      final d1 = json['data'] as Map<String, dynamic>;
      if (d1['data'] is Map<String, dynamic>) {
        final d2 = d1['data'] as Map<String, dynamic>;
        data = d2['attributes'] is Map<String, dynamic>
            ? d2['attributes'] as Map<String, dynamic>
            : d2;
      } else if (d1['attributes'] is Map<String, dynamic>) {
        data = d1['attributes'] as Map<String, dynamic>;
      } else {
        data = d1;
      }
    } else if (json['attributes'] is Map<String, dynamic>) {
      data = json['attributes'] as Map<String, dynamic>;
    }

    dynamic findRawId() {
      if (json['data'] is Map<String, dynamic>) {
        final d1 = json['data'] as Map<String, dynamic>;
        if (d1['data'] is Map<String, dynamic>) {
          final d2 = d1['data'] as Map<String, dynamic>;
          if (d2['id'] != null) return d2['id'];
        }
        if (d1['id'] != null) return d1['id'];
      }
      return data['id'] ?? json['id'] ?? '0';
    }

    final rawId = findRawId();
    final parsedId = int.tryParse(rawId.toString()) ?? 0;

    DateTime parseDate(dynamic raw) {
      if (raw == null) return DateTime.now();
      return DateTime.tryParse(raw.toString()) ?? DateTime.now();
    }

    String extractCode() {
      final candidates = [
        data['registration_code'],
        data['code'],
        data['ticket_code'],
        data['registration_number'],
        data['number'],
        data['uuid'],
        json['data']?['data']?['attributes']?['registration_code'],
        json['data']?['attributes']?['registration_code'],
        json['registration_code'],
      ];
      for (final candidate in candidates) {
        if (candidate != null && candidate.toString().trim().isNotEmpty) {
          return candidate.toString().trim();
        }
      }
      if (parsedId > 0) {
        return 'REG-${parsedId.toString().padLeft(6, '0')}';
      }
      return 'REG-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    }

    return PublicRegistrationResponse(
      id: parsedId,
      registrationCode: extractCode(),
      status:
          data['status']?.toString() ??
          json['status']?.toString() ??
          'confirmed',
      paymentStatus:
          data['payment_status']?.toString() ??
          json['payment_status']?.toString() ??
          'free',
      totalPrice:
          double.tryParse(
            data['total_price']?.toString() ??
                json['total_price']?.toString() ??
                '0',
          ) ??
          0.0,
      amountPaid:
          double.tryParse(
            data['amount_paid']?.toString() ??
                json['amount_paid']?.toString() ??
                '0',
          ) ??
          0.0,
      registeredAt: parseDate(data['registered_at'] ?? json['registered_at']),
      registrantName:
          data['registrant_name']?.toString() ??
          data['guest_name']?.toString() ??
          data['full_name']?.toString(),
      registrantEmail:
          data['registrant_email']?.toString() ??
          data['guest_email']?.toString() ??
          data['email']?.toString(),
    );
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
}
