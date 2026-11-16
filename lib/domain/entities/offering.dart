class OfferingCategory {
  final int id;
  final String name;
  final String? description;
  final String? color;

  const OfferingCategory({
    required this.id,
    required this.name,
    this.description,
    this.color,
  });
}

class OfferingCheckoutResult {
  final int id;
  final String checkoutUrl;
  final String stripeSessionId;
  final double amount;
  final String currency;
  final String status;

  const OfferingCheckoutResult({
    required this.id,
    required this.checkoutUrl,
    required this.stripeSessionId,
    required this.amount,
    required this.currency,
    required this.status,
  });
}

class CertificateRequestResult {
  final int year;
  final String? sentToEmail;
  final String? sentToWhatsapp;
  final String message;

  const CertificateRequestResult({
    required this.year,
    this.sentToEmail,
    this.sentToWhatsapp,
    required this.message,
  });
}
