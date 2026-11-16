import '../entities/offering.dart';

abstract class OfferingRepository {
  Future<List<OfferingCategory>> getCategories({required int memberId});
  Future<OfferingCheckoutResult> createCheckout({
    required int memberId,
    required int categoryId,
    required double amount,
    String? notes,
  });
  Future<CertificateRequestResult> requestCertificate({
    required int memberId,
    required int year,
  });
}
