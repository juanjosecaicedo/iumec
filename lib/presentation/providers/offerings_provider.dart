import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/offering.dart';
import '../../domain/usecases/create_offering_checkout_usecase.dart';
import '../../domain/usecases/get_offering_categories_usecase.dart';
import '../../domain/usecases/request_donation_certificate_usecase.dart';

@lazySingleton
class OfferingsProvider extends ChangeNotifier {
  final GetOfferingCategoriesUseCase _getCategories;
  final CreateOfferingCheckoutUseCase _createCheckout;
  final RequestDonationCertificateUseCase _requestCertificate;

  OfferingsProvider(
    this._getCategories,
    this._createCheckout,
    this._requestCertificate,
  );

  List<OfferingCategory> _categories = [];
  bool _loadingCategories = false;
  String? _categoriesError;
  bool _submitting = false;
  String? _actionError;
  CertificateRequestResult? _lastCertResult;

  List<OfferingCategory> get categories => _categories;
  bool get loadingCategories => _loadingCategories;
  String? get categoriesError => _categoriesError;
  bool get submitting => _submitting;
  String? get actionError => _actionError;
  CertificateRequestResult? get lastCertResult => _lastCertResult;

  Future<void> loadCategories(int memberId) async {
    if (_loadingCategories) return;
    _loadingCategories = true;
    _categoriesError = null;
    notifyListeners();
    try {
      _categories = await _getCategories(memberId: memberId);
    } on Failure catch (f) {
      _categoriesError = f.message;
    } catch (_) {
      _categoriesError = 'Error inesperado al cargar las categorías.';
    } finally {
      _loadingCategories = false;
      notifyListeners();
    }
  }

  Future<OfferingCheckoutResult?> checkout({
    required int memberId,
    required int categoryId,
    required double amount,
    String? notes,
  }) async {
    if (_submitting) return null;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      return await _createCheckout(
        memberId: memberId,
        categoryId: categoryId,
        amount: amount,
        notes: notes,
      );
    } on Failure catch (f) {
      _actionError = f.message;
      return null;
    } catch (_) {
      _actionError = 'No se pudo iniciar el pago con Stripe.';
      return null;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<CertificateRequestResult?> requestCertificate({
    required int memberId,
    required int year,
  }) async {
    if (_submitting) return null;
    _submitting = true;
    _actionError = null;
    notifyListeners();
    try {
      _lastCertResult = await _requestCertificate(
        memberId: memberId,
        year: year,
      );
      return _lastCertResult;
    } on Failure catch (f) {
      _actionError = f.message;
      return null;
    } catch (_) {
      _actionError = 'No se pudo solicitar el certificado.';
      return null;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
