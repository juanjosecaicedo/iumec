import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/daily_challenge.dart';
import 'daily_challenge_passage_screen.dart';
import 'daily_challenge_question_screen.dart';

/// The screen that plays a question: the passage to complete, or the options.
Widget dailyChallengePlayScreen(DailyChallengeQuestion question, {bool isPractice = false}) =>
    question.isPassage && question.passage != null
        ? DailyChallengePassageScreen(question: question, isPractice: isPractice)
        : DailyChallengeQuestionScreen(question: question, isPractice: isPractice);
