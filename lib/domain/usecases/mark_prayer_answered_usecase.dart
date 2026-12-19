import 'package:injectable/injectable.dart';
import '../entities/prayer_request.dart';
import '../repositories/prayer_request_repository.dart';

@lazySingleton
class MarkPrayerAnsweredUseCase {
  final PrayerRequestRepository _repository;
  const MarkPrayerAnsweredUseCase(this._repository);

  Future<PrayerRequest> call({
    required int id,
    required int memberId,
    String? answeredNote,
    bool shareAsTestimony = false,
    bool testimonyAnonymous = false,
  }) => _repository.markAnswered(
        id: id,
        memberId: memberId,
        answeredNote: answeredNote,
        shareAsTestimony: shareAsTestimony,
        testimonyAnonymous: testimonyAnonymous,
      );
}
