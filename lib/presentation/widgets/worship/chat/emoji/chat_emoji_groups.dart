import 'package:material_ui/material_ui.dart';
import '../../../../../domain/entities/emoji.dart';

/// Tabs of the emoji picker: null is "frequently used", then each group.
const List<EmojiGroup?> chatEmojiTabs = [null, ...EmojiGroup.values];

/// Spanish label of a tab (a translation key).
String chatEmojiTabLabel(EmojiGroup? group) => switch (group) {
  null => 'Usados con frecuencia',
  EmojiGroup.smileys => 'Caras y emociones',
  EmojiGroup.people => 'Personas',
  EmojiGroup.nature => 'Animales y naturaleza',
  EmojiGroup.food => 'Comida y bebida',
  EmojiGroup.travel => 'Viajes y lugares',
  EmojiGroup.activities => 'Actividades',
  EmojiGroup.objects => 'Objetos',
  EmojiGroup.symbols => 'Símbolos',
  EmojiGroup.flags => 'Banderas',
};

IconData chatEmojiTabIcon(EmojiGroup? group) => switch (group) {
  null => Icons.schedule,
  EmojiGroup.smileys => Icons.emoji_emotions_outlined,
  EmojiGroup.people => Icons.person_outline,
  EmojiGroup.nature => Icons.eco_outlined,
  EmojiGroup.food => Icons.local_cafe_outlined,
  EmojiGroup.travel => Icons.directions_car_outlined,
  EmojiGroup.activities => Icons.sports_soccer_outlined,
  EmojiGroup.objects => Icons.lightbulb_outline,
  EmojiGroup.symbols => Icons.favorite_border,
  EmojiGroup.flags => Icons.flag_outlined,
};
