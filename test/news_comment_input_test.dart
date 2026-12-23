import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/design_system.dart';
import 'package:iumec/presentation/widgets/news/news_comment_input.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final dark in [false, true]) {
    testWidgets('the send button is green on light green (dark: $dark)', (tester) async {
      final theme = dark ? LuminaFaithDesignSystem.darkThemeData : LuminaFaithDesignSystem.themeData;
      var sent = 0;
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(body: NewsCommentInput(controller: controller, onSend: () => sent++)),
        ),
      );

      final button = find.byType(IconButton);
      final fill = tester.widget<Material>(find.descendant(of: button, matching: find.byType(Material)).first);
      expect(fill.color, theme.colorScheme.primaryContainer);
      final icon = tester.widget<RichText>(find.descendant(of: button, matching: find.byType(RichText)));
      expect(icon.text.style?.color, theme.colorScheme.primary);
      expect(tester.getSize(button), const Size(48, 48));

      await tester.tap(button);
      expect(sent, 1);
    });
  }
}
