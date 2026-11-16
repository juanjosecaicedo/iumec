import 'package:injectable/injectable.dart';
import '../entities/offering.dart';
import '../repositories/offering_repository.dart';

@lazySingleton
class RequestDonationCertificateUseCase {
  final OfferingRepository _repository;
  const RequestDonationCertificateUseCase(this._repository);

  Future<CertificateRequestResult> call({
    required int memberId,
    required int year,
  }) => _repository.requestCertificate(memberId: memberId, year: year);
}
