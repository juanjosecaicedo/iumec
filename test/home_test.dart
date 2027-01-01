import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:iumec/core/utils/daily_verse_formatters.dart';
import 'package:iumec/core/utils/next_service.dart';
import 'package:iumec/domain/entities/church.dart';
import 'package:iumec/domain/entities/church_service.dart';
import 'package:iumec/domain/entities/service_exception.dart';
import 'package:iumec/presentation/widgets/home/home_agenda_row.dart';
import 'package:iumec/presentation/widgets/home/home_agenda_section.dart';
import 'package:iumec/presentation/widgets/home/home_layout.dart';
import 'package:iumec/presentation/widgets/news/news_emoji_text.dart';
import 'package:material_ui/material_ui.dart';

ChurchService service(int day, String time, {List<ServiceException> changes = const []}) => ChurchService(
  id: '$day$time',
  name: 'Culto',
  startTime: time,
  endTime: '20:00',
  day: day,
  upcomingExceptions: changes,
);

Church church(String id, List<ChurchService> services) => Church(id: id, name: 'IUMEC $id', services: services);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('es_CO', null);
  });

  group('next service', () {
    final monday = DateTime(2026, 12, 28, 11);

    test("is the member's church's, even if another one meets before", () {
      final churches = [
        church('1', [service(1, '18:00')]),
        church('2', [service(2, '18:00')]),
      ];
      expect(nextServiceOf(churches, now: monday)?.church.id, '1');
      final own = nextServiceOf(churches, churchId: 2, now: monday);
      expect(own?.church.id, '2');
      expect(own?.startsAt, DateTime(2026, 12, 29, 18));
    });

    test('one that already began today is for next week', () {
      final next = nextServiceOf([church('1', [service(1, '09:00')])], now: monday);
      expect(next?.startsAt, DateTime(2027, 1, 4, 9));
    });

    test('skips one called off and follows one moved', () {
      ServiceException change(String type, {String? at}) =>
          ServiceException(id: '1', exceptionDate: '2026-12-29', type: type, overrideStartTime: at);
      final off = service(2, '18:00', changes: [change('cancelled')]);
      expect(nextServiceOf([church('1', [off])], now: monday)?.startsAt, DateTime(2027, 1, 5, 18));
      final moved = service(2, '18:00', changes: [change('rescheduled', at: '16:30')]);
      expect(nextServiceOf([church('1', [moved])], now: monday)?.startsAt, DateTime(2026, 12, 29, 16, 30));
    });

    test('without services there is none', () => expect(nextServiceOf([church('1', [])], now: monday), isNull));
  });

  test('a verse gets one pair of quotes, never two', () {
    expect(quotedVerse('El Señor es mi pastor'), '“El Señor es mi pastor”');
    expect(quotedVerse('“El Señor es mi pastor”'), '“El Señor es mi pastor”');
    expect(quotedVerse('"El Señor es mi pastor" '), '“El Señor es mi pastor”');
  });

  test('a heart in a comment uses the emoji font, the words do not', () {
    final spans = emojiSpans('Amén ❤️ hermanos').cast<TextSpan>();
    expect(spans.map((s) => s.text), ['Amén ', '❤️', ' hermanos']);
    expect(spans.first.style, isNull);
    expect(spans[1].style?.fontFamilyFallback, contains('Noto Color Emoji'));
  });

  test('churches go by their short name', () {
    expect(HomeAgendaSection.shortChurch('IUMEC Guachené Luz y Verdad'), 'Guachené Luz y Verdad');
    expect(HomeAgendaSection.shortChurch('IUMEC'), 'IUMEC');
  });

  testWidgets('a date weeks away shows its month', (tester) async {
    final far = DateTime.now().add(const Duration(days: 40));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeAgendaRow(date: far, title: 'Campamento', place: '', onTap: () {}),
        ),
      ),
    );
    final month = DateFormat.MMM('es_CO').format(far).replaceAll('.', '').toLowerCase();
    expect(find.text(month), findsOneWidget);
  });

  testWidgets('a row tells the day, the time and the place', (tester) async {
    final today = DateTime.now();
    final soon = DateTime(today.year, today.month, today.day + 1, 18);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: HomeAgendaRow(date: soon, title: 'Culto', place: 'Guachené', onTap: () {}),
        ),
      ),
    );
    expect(find.text(DateFormat.E('es_CO').format(soon).replaceAll('.', '').toLowerCase()), findsOneWidget);
    expect(find.text('${soon.day}'), findsOneWidget);
    expect(find.textContaining('Culto, 6:00'), findsOneWidget);
  });

  // Phone, tablet portrait, tablet landscape and computer.
  for (final (width, columns) in [(390.0, 1), (700.0, 1), (900.0, 2), (1440.0, 2)]) {
    testWidgets('at ${width.toInt()} px it has $columns column(s)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HomeLayout(
                top: SizedBox.shrink(),
                before: [Text('asignación')],
                verse: Text('versículo'),
                after: [Text('juegos')],
                admin: SizedBox.shrink(),
                community: Text('comunidad'),
                news: Text('noticias'),
                footer: Text('pie'),
              ),
            ),
          ),
        ),
      );
      final verse = tester.getTopLeft(find.text('versículo'));
      final games = tester.getTopLeft(find.text('juegos'));
      expect(games.dx > verse.dx + 300, columns == 2);
      final news = tester.getRect(find.byWidgetPredicate((w) => w is Text && w.data == 'noticias'));
      if (width == 390) expect(news.left, 0);
    });
  }
}
