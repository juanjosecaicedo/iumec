import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/daily_challenge_model.dart';
import 'package:iumec/presentation/widgets/daily_challenge/passage/passage_answer_controller.dart';

void main() {
  final questionJson = {
    'id': 7,
    'date': '2026-12-08',
    'number': 3,
    'total': 3,
    'state': 'current',
    'type': 'passage',
    'difficulty': 'medium',
    'points': 25,
    'question': 'Completa el pasaje',
    'options': [],
    'passage': {
      'reference': 'Juan 3:16',
      'version': 'Reina-Valera 1909',
      'segments': [
        {'text': 'Porque de tal manera'},
        {'blank': 0, 'length': 3, 'hint': null},
        {'text': 'Dios al'},
        {'blank': 1, 'length': 5, 'hint': null},
        {'text': ',', 'attached': true},
      ],
      'blanks': 2,
      'mode': 'bank',
      'bank': ['mundo', 'Padre', 'amó'],
      'points_per_word': 4,
      'perfect_bonus': 5,
    },
    'answer': null,
  };

  test('reads a passage question', () {
    final q = DailyChallengeQuestionModel.fromJson(questionJson);
    expect(q.isPassage, isTrue);
    expect(q.passage!.segments.where((s) => s.isBlank).length, 2);
    expect(q.passage!.segments.last.attached, isTrue);
    expect(q.passage!.source, 'Juan 3:16 · Reina-Valera 1909');
    expect(q.title, 'Completa el pasaje · Juan 3:16');
  });

  test('bank words fill the next empty blank and come back when tapped', () {
    final q = DailyChallengeQuestionModel.fromJson(questionJson);
    final answer = PassageAnswerController(q.passage!);

    answer.pick(2);
    answer.pick(0);
    expect(answer.ready, isTrue);
    expect(answer.words, ['amó', 'mundo']);

    answer.clear(0);
    expect(answer.nextEmpty, 0);
    expect(answer.isUsed(2), isFalse);
    answer.dispose();
  });

  test('reads the revealed words of an answered passage', () {
    final answer = DailyChallengeAnswerModel.fromJson({
      'selected_option_id': null,
      'is_correct': false,
      'is_practice': false,
      'points_awarded': 6,
      'passage': {
        'text': 'Porque de tal manera amó Dios al mundo,',
        'blank_indexes': [4, 7],
        'given': ['amó', 'Padre'],
        'expected': ['amó', 'mundo'],
        'results': [true, false],
        'correct_blanks': 1,
        'total_blanks': 2,
      },
    });
    expect(answer.passage!.correctBlanks, 1);
    expect(answer.passage!.perfect, isFalse);
    expect(answer.passage!.expected.last, 'mundo');
  });
}
