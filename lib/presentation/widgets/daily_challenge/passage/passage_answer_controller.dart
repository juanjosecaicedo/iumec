import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_passage.dart';

/// The member's words while completing a passage. With a word bank, each blank
/// holds the index of a bank word; when typing, each blank has a text field.
class PassageAnswerController extends ChangeNotifier {
  final DailyChallengePassage passage;
  final List<int?> _picked;
  final List<TextEditingController> typed;

  PassageAnswerController(this.passage)
      : _picked = List<int?>.filled(passage.blanks, null),
        typed = passage.typing ? List.generate(passage.blanks, (_) => TextEditingController()) : const [] {
    for (final field in typed) {
      field.addListener(notifyListeners);
    }
  }

  /// The first blank still empty, where the next bank word goes.
  int get nextEmpty => _picked.indexOf(null);

  bool isUsed(int bankIndex) => _picked.contains(bankIndex);

  /// The bank word in a blank, or null while empty.
  String? wordAt(int blank) {
    final index = _picked[blank];
    return index == null ? null : passage.bank[index];
  }

  /// Which bank word is in a blank, for its color; null while empty.
  int? pickedAt(int blank) => _picked[blank];

  void pick(int bankIndex) {
    final blank = nextEmpty;
    if (blank < 0 || isUsed(bankIndex)) return;
    _picked[blank] = bankIndex;
    notifyListeners();
  }

  void clear(int blank) {
    if (_picked[blank] == null) return;
    _picked[blank] = null;
    notifyListeners();
  }

  bool get ready => passage.typing
      ? typed.every((field) => field.text.trim().isNotEmpty)
      : !_picked.contains(null);

  /// One word per blank, in reading order, as the API expects.
  List<String> get words => passage.typing
      ? typed.map((field) => field.text.trim()).toList()
      : List.generate(passage.blanks, (i) => wordAt(i) ?? '');

  @override
  void dispose() {
    for (final field in typed) {
      field.dispose();
    }
    super.dispose();
  }
}
