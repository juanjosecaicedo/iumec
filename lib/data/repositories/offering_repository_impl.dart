import 'package:injectable/injectable.dart';
import '../../domain/entities/offering.dart';
import '../../domain/repositories/offering_repository.dart';
import '../sources/remote/offering_remote_data_source.dart';

@LazySingleton(as: OfferingRepository)
class OfferingRepositoryImpl implements OfferingRepository {
  final OfferingRemoteDataSource _remote;
  const OfferingRepositoryImpl(this._remote);

  @override
  Future<List<OfferingCategory>> getCategories({required int memberId}) =>
      _remote.getCategories(memberId: memberId);

  @override
  Future<OfferingCheckoutResult> createCheckout({
    required int memberId,
    required int categoryId,
    required double amount,
    String? notes,
  }) => _remote.createCheckout(
        memberId: memberId,
        categoryId: categoryId,
        amount: amount,
        notes: notes,
      );

  @override
  Future<CertificateRequestResult> requestCertificate({
    required int memberId,
    required int year,
  }) => _remote.requestCertificate(memberId: memberId, year: year);
}
