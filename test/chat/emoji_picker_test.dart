import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/emoji_text.dart';
import 'package:iumec/data/sources/local/emoji_catalog_data.dart';
import 'package:iumec/data/sources/local/emoji_local_data_source.dart';
import 'package:iumec/domain/entities/emoji.dart';
import 'package:iumec/domain/entities/emoji_preferences.dart';
import 'package:iumec/domain/repositories/emoji_repository.dart';
import 'package:iumec/domain/usecases/get_emoji_catalog_usecase.dart';
import 'package:iumec/domain/usecases/get_emoji_preferences_usecase.dart';
import 'package:iumec/domain/usecases/save_emoji_preferences_usecase.dart';
import 'package:iumec/domain/usecases/search_emojis_usecase.dart';
import 'package:iumec/presentation/providers/emoji_picker_provider.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_composer.dart';
import 'package:material_ui/material_ui.dart';

final catalog = parseEmojiCatalog(emojiCatalogData);

class FakeEmojiRepository implements EmojiRepository {
  EmojiPreferences saved;
  FakeEmojiRepository([this.saved = const EmojiPreferences()]);

  @override
  List<Emoji> getCatalog() => catalog;

  @override
  Future<EmojiPreferences> getPreferences() async => saved;

  @override
  Future<void> savePreferences(EmojiPreferences preferences) async =>
      saved = preferences;
}

EmojiPickerProvider picker(FakeEmojiRepository repo) => EmojiPickerProvider(
  GetEmojiCatalogUseCase(repo),
  GetEmojiPreferencesUseCase(repo),
  SaveEmojiPreferencesUseCase(repo),
  const SearchEmojisUseCase(),
);

Emoji byChar(String c) => catalog.firstWhere((e) => e.char == c);

void main() {
  group('catalog and search', () {
    test('has every group, with names in both languages and tones', () {
      expect(catalog.length, greaterThan(1500));
      expect(catalog.map((e) => e.group).toSet(), EmojiGroup.values.toSet());
      final thumb = byChar('👍');
      expect(thumb.name, 'pulgar hacia arriba');
      expect(thumb.nameEn, 'thumbs up');
      expect(thumb.withTone(3), '👍🏽');
      expect(thumb.withTone(0), '👍');
    });

    test('finds by Spanish or English words, ignoring accents', () {
      const search = SearchEmojisUseCase();
      expect(search(catalog, 'corazón rojo').map((e) => e.char), contains('❤️'));
      expect(search(catalog, 'cora').map((e) => e.char), contains('❤️'));
      expect(search(catalog, 'pray').map((e) => e.char), contains('🙏'));
      expect(search(catalog, '  '), isEmpty);
      expect(search(catalog, 'zzzzqq'), isEmpty);
    });
  });

  group('text helpers', () {
    test('inserts at the cursor and deletes a whole emoji', () {
      final c = TextEditingController(text: 'Hola mundo')
        ..selection = const TextSelection.collapsed(offset: 4);
      insertAtCursor(c, '👋🏽');
      expect(c.text, 'Hola👋🏽 mundo');
      deleteBeforeCursor(c);
      expect(c.text, 'Hola mundo');
      expect(c.selection.baseOffset, 4);
      c.text = 'Familia 👨‍👩‍👧';
      deleteBeforeCursor(c);
      expect(c.text, 'Familia ');
    });

    test('knows messages of only a few emojis', () {
      expect(isOnlyEmojis('🙏'), isTrue);
      expect(isOnlyEmojis('❤️ 👍🏽'), isTrue);
      expect(isOnlyEmojis('🙏🙏🙏🙏'), isFalse);
      expect(isOnlyEmojis('Amén 🙏'), isFalse);
      expect(isOnlyEmojis(''), isFalse);
    });
  });

  group('picker state', () {
    test('remembers recent emojis and the chosen tone', () async {
      final repo = FakeEmojiRepository(const EmojiPreferences(recent: ['🔥']));
      final p = picker(repo);
      await p.load();
      expect(p.group, isNull);
      expect(p.choices.map((c) => c.char), ['🔥']);
      expect(p.pickTone(byChar('🙌'), 4), '🙌🏾');
      expect(repo.saved.recent.first, '🙌🏾');
      expect(repo.saved.tones['🙌'], 4);
      expect(p.choices.map((c) => c.char), ['🔥'], reason: 'kept while open');
      p.showGroup(EmojiGroup.people);
      expect(p.choices.firstWhere((c) => c.emoji.char == '🙌').char, '🙌🏾');
      p.showGroup(null);
      expect(p.choices.map((c) => c.char), ['🙌🏾', '🔥']);
    });
  });

  group('composer', () {
    // Tests run in English (the default locale of MaterialApp).
    Future<TextField> open(WidgetTester tester, double width) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final p = picker(FakeEmojiRepository());
      await p.load();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: WorshipChatComposer(onSend: (text, files, mentions) {}, emojiPicker: p),
          ),
        ),
      ));
      await tester.tap(find.byTooltip('Emojis'));
      await tester.pumpAndSettle();
      return tester.widget<TextField>(find.byType(TextField).first);
    }

    testWidgets('on a phone the panel replaces the keyboard', (tester) async {
      final field = await open(tester, 390);
      expect(find.byTooltip('Show the keyboard'), findsOneWidget);
      await tester.tap(find.text('😀').first);
      expect(field.controller!.text, '😀');
      await tester.tap(find.byTooltip('Delete'));
      expect(field.controller!.text, '');
      await tester.tap(find.byWidget(field));
      await tester.pumpAndSettle();
      expect(find.text('😀'), findsNothing);
    });

    testWidgets('on a computer it floats and closes with a tap outside',
        (tester) async {
      final field = await open(tester, 1200);
      expect(find.byTooltip('Emojis'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'cora');
      await tester.pumpAndSettle();
      await tester.tap(find.text('❤️').first);
      expect(field.controller!.text, '❤️');
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text('Search emoji'), findsNothing);
    });
  });
}
