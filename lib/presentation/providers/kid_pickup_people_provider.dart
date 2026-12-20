import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/kids/kid_pickup_person.dart';
import '../../domain/usecases/add_kid_pickup_person_usecase.dart';
import '../../domain/usecases/get_kid_pickup_people_usecase.dart';
import '../../domain/usecases/remove_kid_pickup_person_usecase.dart';
import '../../domain/usecases/update_kid_pickup_photo_usecase.dart';

/// The people allowed to pick up the children; parents upload their photos here.
@lazySingleton
class KidPickupPeopleProvider extends ChangeNotifier {
  final GetKidPickupPeopleUseCase _get;
  final AddKidPickupPersonUseCase _add;
  final UpdateKidPickupPhotoUseCase _updatePhoto;
  final RemoveKidPickupPersonUseCase _remove;

  KidPickupPeopleProvider(this._get, this._add, this._updatePhoto, this._remove);

  List<KidPickupPerson> people = const [];
  bool loading = false;
  String? error;
  int _photoVersion = 0;

  /// Changes after each upload so cached images are fetched again.
  int get photoVersion => _photoVersion;

  Uri photoUri(int memberId, int personId) =>
      _remove.photoUri(memberId, personId).replace(queryParameters: {
        'member_id': '$memberId',
        'v': '$_photoVersion',
      });

  Future<void> load(int memberId) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      people = await _get(memberId);
    } on Failure catch (failure) {
      error = failure.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> add(int memberId, NewKidPickupPerson person) async {
    final created = await _add(memberId, person);
    people = [...people, created];
    _photoVersion++;
    notifyListeners();
  }

  Future<void> updatePhoto(int memberId, int personId, String photoPath) async {
    final updated = await _updatePhoto(memberId, personId, photoPath);
    people = [for (final p in people) p.id == personId ? updated : p];
    _photoVersion++;
    notifyListeners();
  }

  Future<void> remove(int memberId, int personId) async {
    final previous = people;
    people = people.where((p) => p.id != personId).toList();
    notifyListeners();
    try {
      await _remove(memberId, personId);
    } catch (_) {
      people = previous;
      notifyListeners();
      rethrow;
    }
  }
}
