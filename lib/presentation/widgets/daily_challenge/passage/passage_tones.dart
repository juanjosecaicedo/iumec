import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The color of each word of the bank, the same in the bank, in the air and
/// in its blank.
Color passageTone(int bankIndex) => switch (bankIndex % 8) {
      6 => GamePalette.pink,
      7 => GamePalette.slate,
      final i => LuminaFaithDesignSystem.wordTone(i),
    };
