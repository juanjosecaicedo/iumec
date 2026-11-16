import '../../domain/entities/offering.dart';

int _toInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is num) return v.round();
  final s = v.toString();
  return int.tryParse(s) ?? double.tryParse(s)?.round() ?? 0;
}

double _toDouble(dynamic v) =>
    v == null ? 0 : (v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0);

String? _toStr(dynamic v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return v.toString();
  return null;
}

class OfferingCategoryModel extends OfferingCategory {
  const OfferingCategoryModel({
    required super.id,
    required super.name,
    super.description,
    super.color,
  });

  factory OfferingCategoryModel.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] is Map<String, dynamic>
        ? json['attributes'] as Map<String, dynamic>
        : json;
    return OfferingCategoryModel(
      id: _toInt(json['id'] ?? attrs['id']),
      name: _toStr(attrs['name']) ?? '',
      description: _toStr(attrs['description']),
      color: _toStr(attrs['color']),
    );
  }
}

class OfferingCheckoutResultModel extends OfferingCheckoutResult {
  const OfferingCheckoutResultModel({
    required super.id,
    required super.checkoutUrl,
    required super.stripeSessionId,
    required super.amount,
    required super.currency,
    required super.status,
  });

  factory OfferingCheckoutResultModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final attrs = data['attributes'] is Map<String, dynamic>
        ? data['attributes'] as Map<String, dynamic>
        : data;
    return OfferingCheckoutResultModel(
      id: _toInt(data['id'] ?? attrs['id']),
      checkoutUrl: _toStr(attrs['checkout_url']) ?? '',
      stripeSessionId: _toStr(attrs['stripe_session_id']) ?? '',
      amount: _toDouble(attrs['amount']),
      currency: _toStr(attrs['currency']) ?? 'COP',
      status: _toStr(attrs['status']) ?? 'pending',
    );
  }
}

class CertificateRequestResultModel extends CertificateRequestResult {
  const CertificateRequestResultModel({
    required super.year,
    super.sentToEmail,
    super.sentToWhatsapp,
    required super.message,
  });

  factory CertificateRequestResultModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return CertificateRequestResultModel(
      year: _toInt(data['year']),
      sentToEmail: _toStr(data['sent_to_email']),
      sentToWhatsapp: _toStr(data['sent_to_whatsapp']),
      message: _toStr(json['message']) ?? '',
    );
  }
}
