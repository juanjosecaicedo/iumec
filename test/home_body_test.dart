import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/design_system.dart';
import 'package:iumec/presentation/widgets/daily_verse/daily_verse_video_thumb.dart';
import 'package:iumec/presentation/widgets/news/news_photo.dart';
import 'package:iumec/presentation/widgets/news_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iumec/presentation/widgets/cheer/cheer_particles.dart';
import 'package:iumec/presentation/widgets/home/home_prayer_card.dart';
import 'support/home_harness.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('es_CO', null);
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(sl.reset);

  Future<void> show(WidgetTester tester, Widget home, {Size size = const Size(390, 2600), double text = 1}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: LuminaFaithDesignSystem.themeData,
        home: Scaffold(body: home),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a member sees their assignment, the verse, the games, what comes and the news', (tester) async {
    await show(tester, await homeHarness());
    double top(String text) => tester.getTopLeft(find.textContaining(text).first).dy;
    final order = [
      'Comparte el versículo del', 'Versículo del día', 'Sopa bíblica', 'Próximos encuentros', 'Oración y testimonios',
      'Ver todas las peticiones', 'Ver todos los testimonios', 'Noticias',
    ].map(top).toList();
    expect(order, [...order]..sort());
    expect(find.text('Completado'), findsOneWidget);
    expect(find.text('Nivel 75'), findsOneWidget);
    expect(find.byType(NewsCard), findsNWidgets(2));
    expect(find.text('Bienvenidos a Casa'), findsNothing);
  });

  testWidgets('the video is a square and the picture of a news keeps the margins', (tester) async {
    await show(tester, await homeHarness(image: 'https://example.com/a.png'));
    expect(tester.getSize(find.byType(DailyVerseVideoThumb)), const Size(56, 56));
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    final photo = tester.getRect(find.byType(NewsPhoto));
    expect((photo.left, photo.right), (16, 390 - 16));
  });

  testWidgets('a member prays for the latest request from the home', (tester) async {
    await show(tester, await homeHarness());
    expect(find.text('12 están orando'), findsOneWidget);
    await tester.tap(find.text('Estoy orando'));
    await tester.pump();
    expect(find.text('13 están orando'), findsOneWidget);
    expect(find.text('Orando'), findsOneWidget);
  });

  final confetti = find.byWidgetPredicate((w) => w is CustomPaint && w.painter is CheerPainter);

  testWidgets('joining in prayer throws confetti that goes away, leaving does not', (tester) async {
    await show(tester, await homeHarness());
    expect(confetti, findsNothing);
    await tester.tap(find.text('Estoy orando'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(confetti, findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(confetti, findsNothing);
    await tester.tap(find.text('Orando'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Estoy orando'), findsOneWidget);
    expect(confetti, findsNothing);
  });

  testWidgets('with reduced motion there is no confetti', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester, await homeHarness());
    await tester.tap(find.text('Estoy orando'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Orando'), findsOneWidget);
    expect(confetti, findsNothing);
  });

  testWidgets('who asked to be anonymous is not named', (tester) async {
    final community = FakeCommunity()..prayer = homePrayer(visibility: 'anonymous');
    await show(tester, await homeHarness(community: community));
    expect(find.text('Anónimo'), findsOneWidget);
    expect(find.text('Marta Lucía Mina'), findsNothing);
  });

  testWidgets('on a small phone with large text, the cards still fit', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await show(tester, await homeHarness());
    tester.view.physicalSize = Size(320 * tester.view.devicePixelRatio, 6000 * tester.view.devicePixelRatio);
    addTearDown(tester.view.reset);
    await tester.pump();
    final card = tester.getRect(find.byType(HomePrayerCard));
    final button = tester.getRect(find.text('Estoy orando'));
    expect(button.top, greaterThan(tester.getRect(find.text('Marta Lucía Mina')).bottom));
    expect(button.right, lessThan(card.right));
  });

  testWidgets('with neither, the whole section goes away', (tester) async {
    final community = FakeCommunity()
      ..prayer = null
      ..testimony = null;
    await show(tester, await homeHarness(community: community));
    expect(find.text('Oración y testimonios'), findsNothing);
  });

  testWidgets('the news have no line to the comments', (tester) async {
    await show(tester, await homeHarness());
    expect(find.textContaining('Ver los'), findsNothing);
  });

  testWidgets('a question to answer comes with its button', (tester) async {
    await show(tester, await homeHarness(pending: true));
    expect(find.text('Responder ahora'), findsOneWidget);
    expect(find.text('Completado'), findsNothing);
  });

  testWidgets('a visitor is welcomed and has no games', (tester) async {
    await show(tester, await homeHarness(visitor: true));
    expect(find.text('Bienvenidos a Casa'), findsOneWidget);
    expect(find.text('Sopa bíblica'), findsNothing);
    expect(find.text('Oración y testimonios'), findsNothing);
    expect(find.byType(NewsCard), findsNWidgets(2));
  });

  testWidgets('a search in the feed does not change the news of the home', (tester) async {
    final feed = FakeNewsFeed([homeNews(1, 'Congreso')]);
    await show(tester, await homeHarness(news: feed));
    feed.show(const [], filtered: true);
    await tester.pump();
    expect(find.byType(NewsCard), findsOneWidget);
    feed.show([homeNews(2, 'Nueva'), homeNews(1, 'Congreso')]);
    await tester.pump();
    expect(find.byType(NewsCard), findsNWidgets(2));
  });

  // Small phone with large text, tablet portrait and landscape, computer.
  for (final (width, text) in [(320.0, 1.4), (820.0, 1.0), (1000.0, 1.0), (1440.0, 1.0)]) {
    testWidgets('fits in ${width.toInt()} px with text at $text', (tester) async {
      await show(tester, await homeHarness(), size: Size(width, 3600), text: text);
      expect(tester.takeException(), isNull);
      expect(find.byType(NewsCard), findsNWidgets(2));
    });
  }
}
