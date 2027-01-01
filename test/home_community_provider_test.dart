import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/prayer_request.dart';
import 'package:iumec/domain/entities/prayer_request_page.dart';
import 'package:iumec/domain/entities/testimony.dart';
import 'package:iumec/domain/repositories/prayer_request_repository.dart';
import 'package:iumec/domain/repositories/prayer_wall_repository.dart';
import 'package:iumec/domain/repositories/testimony_repository.dart';
import 'package:iumec/domain/usecases/archive_prayer_request_usecase.dart';
import 'package:iumec/domain/usecases/create_prayer_request_usecase.dart';
import 'package:iumec/domain/usecases/create_testimony_usecase.dart';
import 'package:iumec/domain/usecases/encourage_testimony_usecase.dart';
import 'package:iumec/domain/usecases/get_prayer_requests_usecase.dart';
import 'package:iumec/domain/usecases/get_testimonies_usecase.dart';
import 'package:iumec/domain/usecases/mark_prayer_answered_usecase.dart';
import 'package:iumec/domain/usecases/renew_prayer_request_usecase.dart';
import 'package:iumec/domain/usecases/toggle_pray_usecase.dart';
import 'package:iumec/presentation/providers/home_community_provider.dart';
import 'package:iumec/presentation/providers/prayer_requests_provider.dart';
import 'package:iumec/presentation/providers/testimonies_provider.dart';
import 'support/home_harness.dart';

class _Prayers implements PrayerRequestRepository, PrayerWallRepository {
  List<PrayerRequest> items = [homePrayer(id: 5), homePrayer(id: 4)];
  bool fails = false;

  @override
  dynamic noSuchMethod(Invocation i) {
    if (fails) return Future<Never>.error(Exception('offline')) as dynamic;
    return switch (i.memberName) {
      #getPrayerRequests => Future.value(
        PrayerRequestPage(items: items, currentPage: 1, lastPage: 1, total: items.length),
      ),
      #togglePray => Future.value(items.first.copyWith(hasPrayed: true, prayersCount: 13)),
      _ => super.noSuchMethod(i),
    };
  }
}

class _Testimonies implements TestimonyRepository {
  @override
  dynamic noSuchMethod(Invocation i) => i.memberName == #getTestimonies
      ? Future.value(const [Testimony(id: 2, churchId: 4, title: 'B', content: ''), Testimony(id: 1, churchId: 4, title: 'A', content: '')])
      : super.noSuchMethod(i);
}

void main() {
  late _Prayers repository;
  late PrayerRequestsProvider wall;
  late HomeCommunityProvider home;

  setUp(() {
    repository = _Prayers();
    final testimonies = _Testimonies();
    wall = PrayerRequestsProvider(
      GetPrayerRequestsUseCase(repository),
      CreatePrayerRequestUseCase(repository),
      TogglePrayUseCase(repository),
      MarkPrayerAnsweredUseCase(repository),
      RenewPrayerRequestUseCase(repository),
      ArchivePrayerRequestUseCase(repository),
    );
    home = HomeCommunityProvider(
      GetPrayerRequestsUseCase(repository),
      GetTestimoniesUseCase(testimonies),
      TogglePrayUseCase(repository),
      EncourageTestimonyUseCase(testimonies),
      wall,
      TestimoniesProvider(
        GetTestimoniesUseCase(testimonies),
        CreateTestimonyUseCase(testimonies),
        EncourageTestimonyUseCase(testimonies),
      ),
    );
  });

  test('it shows the newest of each', () async {
    await home.load(9);
    expect((home.prayer?.id, home.testimony?.id), (5, 2));
  });

  test('if the requests fail, the testimony is still there', () async {
    repository.fails = true;
    await home.load(9);
    expect((home.prayer, home.testimony?.id), (null, 2));
  });

  test('praying here updates the count, and a failure says so', () async {
    await home.load(9);
    expect(await home.togglePray(), isTrue);
    expect((home.prayer?.hasPrayed, home.prayer?.prayersCount), (true, 13));
    repository.fails = true;
    expect(await home.togglePray(), isFalse);
    expect(home.praying, isFalse);
  });

  test('once answered on the wall, the one before takes its place', () async {
    await home.load(9);
    await wall.loadWall(9);
    repository.items = [homePrayer(id: 4)];
    wall.applyUpdate(homePrayer(id: 5, status: 'answered'));
    await pumpEventQueue();
    expect(home.prayer?.id, 4);
  });

  test('a new one on the wall comes to the home', () async {
    await home.load(9);
    repository.items = [homePrayer(id: 6), homePrayer(id: 5)];
    await wall.loadWall(9);
    expect(home.prayer?.id, 6);
  });
}
