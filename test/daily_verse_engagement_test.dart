import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iumec/core/l10n/app_localization_delegates.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/core/utils/daily_verse_formatters.dart';
import 'package:iumec/core/utils/summary_markup.dart';
import 'package:iumec/data/models/daily_verse_engagement_model.dart';
import 'package:iumec/data/models/daily_verse_model.dart';
import 'package:iumec/data/models/my_daily_verse_model.dart';
import 'package:iumec/domain/entities/daily_verse.dart';
import 'package:iumec/domain/entities/daily_verse_engagement.dart';
import 'package:iumec/domain/entities/daily_verse_live_event.dart';
import 'package:iumec/domain/usecases/get_daily_verse_engagement_usecase.dart';
import 'package:iumec/domain/usecases/set_daily_verse_reaction_usecase.dart';
import 'package:iumec/domain/usecases/watch_daily_verse_usecase.dart';
import 'package:iumec/presentation/daily_verse/daily_verse_story_screen.dart';
import 'package:iumec/presentation/providers/daily_verse_engagement_provider.dart';
import 'support/daily_verse_fakes.dart';

class _FakeEngagementRepository extends FakeVerseEngagement {
  @override
  Future<DailyVerseEngagementSummary> setReaction(int verseId, DailyVerseViewer viewer, String? reaction) {
    if (failReaction) throw const ForbiddenFailure('Solo miembros');
    return super.setReaction(verseId, viewer, reaction);
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Summary markup', () {
    test('converts markup to HTML and back', () {
      const markup = '# Título\nTexto **fuerte** y _suave_ <b>\n\n- uno\n- dos\n> cita';
      final html = summaryMarkupToHtml(markup)!;
      expect(html, contains('<h3>Título</h3>'));
      expect(html, contains('<strong>fuerte</strong>'));
      expect(html, contains('<em>suave</em>'));
      expect(html, contains('&lt;b&gt;'));
      expect(html, contains('<ul><li>uno</li><li>dos</li></ul>'));
      expect(html, contains('<blockquote><p>cita</p></blockquote>'));
      expect(summaryMarkupToHtml(summaryHtmlToMarkup(html)), html);
    });

    test('empty markup produces null so the summary is removed', () {
      expect(summaryMarkupToHtml('  \n\n '), isNull);
      expect(summaryHtmlToMarkup(null), '');
    });

    test('summary story duration follows reading time within bounds', () {
      expect(dailyVerseSummarySeconds('<p>Hola</p>', 8), 8);
      expect(dailyVerseSummarySeconds('<p>${List.filled(100, 'palabra').join(' ')}</p>', 8), 29);
      expect(dailyVerseSummarySeconds('<p>${List.filled(1000, 'p').join(' ')}</p>', 8), 60);
    });
  });

  group('Models', () {
    test('today parses summary, engagement config and summary counts', () {
      final today = DailyVerseTodayModel.fromJson({
        'data': {
          'id': '5',
          'attributes': {'verse_text': 'Texto', 'summary_html': '<p>Reflexión</p>', 'source_type': 'daily_verse'},
        },
        'meta': {
          'enabled': true,
          'source': 'scheduled',
          'app_config': {
            'engagement': {'reactions_enabled': true, 'comments_enabled': true, 'comments_max_length': 300},
          },
          'engagement': {'reactions': {'pray': 4}, 'reactions_total': 4, 'comments_count': 2, 'my_reaction': 'pray'},
        },
      });
      expect(today.verse!.hasSummary, isTrue);
      expect(today.supportsEngagement, isTrue);
      expect(today.appConfig.engagement.commentsMaxLength, 300);
      expect(today.appConfig.engagement.canComment(identified: false), isFalse);
      expect(today.engagement!.count('pray'), 4);
      expect(today.engagement!.myReaction, 'pray');
    });

    test('my publications page parses stats and totals', () {
      final page = MyDailyVerseModel.pageFromJson({
        'data': [
          {
            'id': '9',
            'attributes': {
              'verse_text': 'Texto',
              'status': 'published',
              'status_label': 'Publicado',
              'is_published': true,
              'has_summary': true,
              'stats': {'unique_viewers': 10, 'story_3_unique_viewers': 4, 'reactions': {'love': 3}, 'reactions_total': 3, 'comments_count': 1},
            },
          },
        ],
        'meta': {'current_page': 1, 'last_page': 2, 'totals': {'published_count': 1, 'reactions_total': 3}},
      });
      expect(page.hasMore, isTrue);
      expect(page.totals.reactionsTotal, 3);
      expect(page.items.single.stats!.story3Viewers, 4);
      expect(page.items.single.stats!.reactions['love'], 3);
    });

    test('daily verse comments parse configured author avatar and omit anonymous avatars', () {
      final visible = DailyVerseCommentModel.fromJson({
        'id': 1,
        'attributes': {
          'author_name': 'Ana',
          'is_anonymous': false,
        },
        'author': {
          'avatar_url': 'https://example.test/avatars/ana.png',
          'avatar_color': '#10B981',
        },
      });
      final anonymous = DailyVerseCommentModel.fromJson({
        'id': 2,
        'attributes': {
          'author_name': 'Anónimo',
          'author': {'avatar_url': 'https://example.test/avatars/hidden.png'},
          'is_anonymous': true,
        },
      });

      expect(visible.avatarUrl, 'https://example.test/avatars/ana.png');
      expect(visible.avatarColor, '#10B981');
      expect(anonymous.avatarUrl, isNull);
      expect(anonymous.avatarColor, isNull);
    });
  });

  group('DailyVerseEngagementProvider', () {
    final live = FakeVerseLive();
    DailyVerseEngagementProvider build(_FakeEngagementRepository repo) =>
        DailyVerseEngagementProvider(
          SetDailyVerseReactionUseCase(repo),
          GetDailyVerseEngagementUseCase(repo),
          WatchDailyVerseUseCase(live),
        )
          ..init(
            verseId: 1,
            viewer: const DailyVerseViewer(memberId: 3),
            config: const DailyVerseEngagementConfig(reactionsEnabled: true),
          );

    test('reacting twice with the same type removes the reaction', () async {
      final repo = _FakeEngagementRepository();
      final provider = build(repo);
      expect(await provider.react('amen'), isNull);
      expect(provider.summary.myReaction, 'amen');
      expect(await provider.react('amen'), isNull);
      expect(provider.summary.myReaction, isNull);
      expect(repo.reactions, ['amen', null]);
    });

    test('failed reaction rolls back and returns the API message', () async {
      final repo = _FakeEngagementRepository()..failReaction = true;
      final provider = build(repo);
      await Future<void>.delayed(Duration.zero);
      expect(await provider.react('love'), 'Solo miembros');
      expect(provider.summary.myReaction, isNull);
      expect(provider.summary.reactionsTotal, 2);
    });

    test('hears the others without losing the own reaction', () async {
      final provider = build(_FakeEngagementRepository());
      await provider.react('amen');
      const totals = DailyVerseEngagementSummary(
        reactions: {'love': 5, 'amen': 1}, reactionsTotal: 6, commentsCount: 4, sharesCount: 3);
      live.events
        ..add(const DailyVerseTotalsChanged(99, DailyVerseEngagementSummary(reactionsTotal: 50)))
        ..add(const DailyVerseTotalsChanged(1, totals));
      expect(provider.summary.sameTotals(totals), isTrue);
      expect(provider.summary.myReaction, 'amen');
    });

    test('asks again when someone else reacts at the same moment', () async {
      final repo = _FakeEngagementRepository();
      final provider = build(repo);
      await Future<void>.delayed(Duration.zero);
      repo.whileReacting = () {
        repo.summary = const DailyVerseEngagementSummary(reactionsTotal: 4, myReaction: 'amen');
        live.events.add(const DailyVerseTotalsChanged(1, DailyVerseEngagementSummary(reactionsTotal: 4)));
      };
      await provider.react('amen');
      expect(provider.summary.reactionsTotal, 4);
      expect(provider.summary.myReaction, 'amen');
    });
  });

  testWidgets('story shows the summary as the last story', (tester) async {
    const today = DailyVerseToday(
      enabled: true,
      source: 'fallback_library',
      date: '2026-11-24',
      appConfig: DailyVerseAppConfig(storyDurationSeconds: 5),
      verse: DailyVerse(
        id: 12,
        sourceType: 'fallback',
        verseText: 'Todo lo puedo en Cristo',
        referenceBook: 'Filipenses',
        referenceChapter: 4,
        referenceVerses: '13',
        formattedReference: 'Filipenses 4:13',
        bibleVersion: 'RVR1960',
        summaryHtml: '<p>Una fuerza que no es nuestra</p>',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        // Spanish for real: without its supported locales the app falls back to English.
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: appLocalizationDelegates,
        home: const DailyVerseStoryScreen(today: today),
      ),
    );
    await tester.pump();
    expect(find.text('“Todo lo puedo en Cristo”'), findsOneWidget);

    final size = tester.getSize(find.byType(DailyVerseStoryScreen));
    await tester.tapAt(Offset(size.width * 0.8, size.height * 0.5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('REFLEXIÓN'), findsOneWidget);
    expect(find.textContaining('Una fuerza que no es nuestra', findRichText: true), findsWidgets);
  });
}
