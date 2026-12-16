import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/core/utils/daily_verse_contrast.dart';
import 'package:iumec/core/utils/daily_verse_draft_validator.dart';
import 'package:iumec/data/models/daily_verse_my_assignment_model.dart';
import 'package:iumec/data/sources/remote/daily_verse_content_remote_data_source.dart';
import 'package:iumec/domain/entities/daily_verse_draft.dart';
import 'package:iumec/domain/entities/daily_verse_my_assignment.dart';
import 'package:iumec/presentation/providers/daily_verse_assignment_provider.dart';
import 'package:iumec/presentation/providers/daily_verse_submit_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/fake_daily_verse_assignments.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('settings from my-assignment', () {
    test('reads palettes, guidelines and the contrast rule', () {
      final config = DailyVerseConfigModel.fromJson({
        'allowed_colors': [
          {'name': 'Azul Real', 'background': '#1E3A8A', 'text': '#FFFFFF'},
          {'name': 'Aurora', 'background': '#000000', 'gradient_end': '#333333', 'text': '#FFFFFF'},
        ],
        'guidelines': ['Graba en vertical.', 'Busca un lugar tranquilo.'],
        'contrast_min_ratio': 4.5,
        'contrast_enforcement': 'block',
        'allow_edit_after_submit': false,
        'require_approval': true,
        'publish_time': '05:00',
      });
      expect(config.colorPresets.map((p) => p.name), ['Azul Real', 'Aurora']);
      expect(config.colorPresets.last.isGradient, isTrue);
      expect(config.guidelines, hasLength(2));
      expect(config.blocksLowContrast, isTrue);
      expect(config.allowEditAfterSubmit, isFalse);
    });
  });

  group('form rules (same as the web)', () {
    const config = DailyVerseConfig(maxLength: 20, videoRequired: true, contrastEnforcement: 'block');

    test('contrast matches the web: white on royal blue is 10.36:1', () {
      expect(dailyVerseContrastRatio('#FFFFFF', '#1E3A8A'), 10.36);
    });

    test('an empty draft fails every required field', () {
      final issues = validateDailyVerseDraft(const DailyVerseDraft(chapter: ''), config);
      expect(issues.keys, containsAll(['verse_text', 'reference_book', 'reference_chapter', 'reference_verses', 'video_path', 'guidelines_confirmed']));
    });

    test('too long text and low contrast are refused when the settings block', () {
      final issues = validateDailyVerseDraft(
        validDraft.copyWith(verseText: 'x' * 21, textColor: '#1E3A8A'),
        config,
      );
      expect(issues['verse_text']?.params['max'], '20');
      expect(issues.containsKey('theme_text_color'), isTrue);
    });

    test('a complete draft passes', () {
      expect(validateDailyVerseDraft(validDraft, const DailyVerseConfig()), isEmpty);
    });
  });

  group('assignment provider', () {
    test('warns once when an assignment the member was working on goes away', () async {
      final repo = FakeAssignmentsRepository()..response = assignmentResponse('accepted');
      final provider = DailyVerseAssignmentProvider(repo);
      await provider.refresh(memberId: 1);
      expect(provider.assignment?.isAccepted, isTrue);

      repo.response = const DailyVerseMyAssignmentResponse(hasAssignment: false);
      await provider.refresh();
      expect(provider.assignment, isNull);
      expect(provider.assignmentChanged, isTrue);
      provider.dismissChange();
      expect(provider.assignmentChanged, isFalse);
    });

    test('a sent verse leaving the list (approved) is no change to warn about', () async {
      final repo = FakeAssignmentsRepository()..response = assignmentResponse('submitted');
      final provider = DailyVerseAssignmentProvider(repo);
      await provider.refresh(memberId: 1);
      repo.response = const DailyVerseMyAssignmentResponse(hasAssignment: false);
      await provider.refresh();
      expect(provider.assignmentChanged, isFalse);
    });

    test('declining is no change to warn about either', () async {
      final repo = FakeAssignmentsRepository()..response = assignmentResponse('notified');
      final provider = DailyVerseAssignmentProvider(repo);
      await provider.refresh(memberId: 1);
      repo.response = const DailyVerseMyAssignmentResponse(hasAssignment: false);
      expect(await provider.respond('reject', reason: 'Viaje'), isTrue);
      expect(repo.decisions, ['reject']);
      expect(provider.assignmentChanged, isFalse);
    });
  });

  group('form provider', () {
    DailyVerseSubmitProvider form(FakeAssignmentsRepository repo) =>
        DailyVerseSubmitProvider(repo)..start(assignmentResponse('accepted').assignment!, const DailyVerseConfig());

    test('does not leave step 1 until it is valid', () {
      final p = form(FakeAssignmentsRepository());
      expect(p.goTo(1), isFalse);
      expect(p.issues.containsKey('verse_text'), isTrue);
      expect(p.issues.containsKey('guidelines_confirmed'), isFalse);
      p.update(validDraft);
      expect(p.goTo(1), isTrue);
      expect(p.step, 1);
    });

    test('server errors land on their field and step', () async {
      final repo = FakeAssignmentsRepository()
        ..submitError = const ValidationFailure('Error', fieldErrors: {'reference_verses': ['Versículos inválidos']});
      final p = form(repo)..update(validDraft);
      p.step = 2;
      expect(await p.send(), isFalse);
      expect(p.issues['reference_verses']?.message, 'Versículos inválidos');
      expect(p.step, 0);
    });

    test('sends the confirmation and the theme as the API expects', () async {
      final repo = FakeAssignmentsRepository();
      final p = form(repo)..update(validDraft);
      expect(await p.send(), isTrue);
      expect(repo.sent?['guidelines_confirmed'], isTrue);
      expect(repo.sent?['theme_background_type'], 'solid');
      expect(repo.sent?.containsKey('video_path'), isFalse);
    });

    test('a reassigned assignment closes the form', () async {
      final repo = FakeAssignmentsRepository()..submitError = const GoneFailure('Ya no es tuya');
      final p = form(repo)..update(validDraft);
      await p.send();
      expect(p.gone, isTrue);
    });
  });

  group('content endpoints', () {
    DailyVerseContentRemoteDataSource source(int status, Map<String, dynamic> body) =>
        DailyVerseContentRemoteDataSource(MockClient((_) async => http.Response(jsonEncode(body), status)));

    test('a revoked token means the assignment is gone', () {
      expect(
        source(410, {'message': 'Revocado', 'error_code': 'token_revoked'}).submit(token: 't', data: const {}),
        throwsA(isA<GoneFailure>()),
      );
    });

    test('validation errors come back by field', () async {
      final call = source(422, {'message': 'Datos inválidos', 'errors': {'verse_text': ['Muy largo']}}).submit(token: 't', data: const {});
      await expectLater(
        call,
        throwsA(isA<ValidationFailure>().having((f) => f.fieldErrors['verse_text'], 'verse_text', ['Muy largo'])),
      );
    });
  });
}
