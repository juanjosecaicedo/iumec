import '../../../../domain/entities/daily_challenge.dart';

/// How an answer went, for the screen that looks back at it.
class ReviewOutcome {
  final DailyChallengeAnswer answer;

  const ReviewOutcome(this.answer);

  /// Share of the answer that was right: a passage can be right in part.
  double get share {
    final p = answer.passage;
    if (p != null && p.totalBlanks > 0) return p.correctBlanks / p.totalBlanks;
    return answer.isCorrect ? 1 : 0;
  }

  bool get perfect => share == 1;

  /// It gets the green check: right, or most of the words of a passage.
  bool get good => share > 0.5;

  /// How far the sun is below its place, as a share of its size: whole when
  /// everything was right, barely out when nothing was.
  double get sunDrop => (0.8 * (1 - share)).clamp(0.0, 0.46);

  String get title {
    if (answer.passage != null) return perfect ? '¡Pasaje perfecto!' : '{n} de {total} palabras';
    return good ? '¡Correcto!' : 'Casi lo logras';
  }

  String get note {
    if (answer.isPractice) return 'Práctica: esta respuesta no suma puntos.';
    if (answer.bonusPoints > 0) return '¡Incluye {bonus} puntos de bonus por tu racha!';
    if (!good) return 'Por participar. ¡Sigue aprendiendo!';
    final p = answer.passage;
    return p != null && p.totalBlanks - p.correctBlanks == 1 ? '¡Casi perfecto!' : '¡Bien hecho!';
  }
}
