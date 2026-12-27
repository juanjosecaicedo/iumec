/// What the member wants to hear and feel while playing. Music starts off:
/// many open the app at church.
class GameSoundSettings {
  final bool effects;
  final bool music;
  final bool vibration;

  const GameSoundSettings({this.effects = true, this.music = false, this.vibration = true});

  GameSoundSettings copyWith({bool? effects, bool? music, bool? vibration}) => GameSoundSettings(
        effects: effects ?? this.effects,
        music: music ?? this.music,
        vibration: vibration ?? this.vibration,
      );
}
