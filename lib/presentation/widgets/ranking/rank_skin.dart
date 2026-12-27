import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// The steps of a podium that is not one of the two rankings.
typedef PodiumDress = ({Color front, Color side});

/// How each game dresses its ranking: a violet stage with lights for the
/// daily challenge, the sky and hills of the game for the word search.
enum RankSkin {
  challenge,
  words;

  bool get isWords => this == words;

  Color stage(BuildContext context) => isWords ? LuminaFaithDesignSystem.wordSky(context).sky : GamePalette.purple;

  /// Text and icons on the stage.
  Color ink(BuildContext context) => isWords ? GamePalette.of(context).ink : Colors.white;

  /// Behind the round buttons, the pill and the tabs.
  Color chrome(BuildContext context) => isWords ? GamePalette.of(context).card : GamePalette.purpleDeep;

  Color get tabOn => isWords ? GamePalette.podiumBlue : Colors.white;
  Color get tabOnInk => isWords ? Colors.white : GamePalette.purpleDeep;

  /// The member's own row.
  Color get mine => isWords ? GamePalette.podiumBlue : GamePalette.podiumViolet;
  Color get front => isWords ? GamePalette.podiumBlue : GamePalette.podiumViolet;
  Color get side => isWords ? GamePalette.podiumBlueSide : GamePalette.podiumVioletSide;
}
