import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/chat_format_edit.dart';
import 'package:iumec/presentation/widgets/worship/chat/format/chat_format_bar.dart';
import 'package:iumec/presentation/widgets/worship/chat/format/chat_format_controller.dart';
import 'package:material_ui/material_ui.dart';

TextEditingValue sel(String text, int start, int end) =>
    TextEditingValue(text: text, selection: TextSelection(baseOffset: start, extentOffset: end));

void main() {
  test('a style goes around the selection, and tapping again takes it off', () {
    final bold = applyChatFormat(sel('Hola mundo', 5, 10), ChatFormatTool.bold);
    expect(bold.text, 'Hola *mundo*');
    expect(chatFormatActive(bold, ChatFormatTool.bold), isTrue);
    expect(applyChatFormat(bold, ChatFormatTool.bold).text, 'Hola mundo');
  });

  test('lists and quotes go at the start of every selected line', () {
    expect(applyChatFormat(sel('pan\nleche', 0, 9), ChatFormatTool.number).text, '1. pan\n2. leche');
    final bullets = applyChatFormat(sel('pan\nleche', 1, 6), ChatFormatTool.bullet);
    expect(bullets.text, '- pan\n- leche');
    expect(applyChatFormat(sel(bullets.text, 0, bullets.text.length), ChatFormatTool.bullet).text, 'pan\nleche');
    expect(applyChatFormat(sel('a\nb', 2, 3), ChatFormatTool.quote).text, 'a\n> b');
  });

  testWidgets('the bar shows only while text is selected, and formats it', (tester) async {
    final controller = ChatFormatController(text: 'Hola mundo');
    final focus = FocusNode();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(children: [
          ChatFormatBar(controller: controller, focusNode: focus),
          TextField(controller: controller, focusNode: focus),
        ]),
      ),
    ));
    focus.requestFocus();
    await tester.pump();
    expect(find.text('B'), findsNothing);
    controller.selection = const TextSelection(baseOffset: 5, extentOffset: 10);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B'));
    await tester.pump();
    expect(controller.text, 'Hola *mundo*');
  });

  testWidgets('cut takes the selection to the clipboard', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    final controller = ChatFormatController(text: 'Hola mundo');
    final focus = FocusNode();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(children: [
          ChatFormatBar(controller: controller, focusNode: focus),
          TextField(controller: controller, focusNode: focus),
        ]),
      ),
    ));
    focus.requestFocus();
    controller.selection = const TextSelection(baseOffset: 4, extentOffset: 10);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.content_cut));
    await tester.pump();
    expect(copied, ' mundo');
    expect(controller.text, 'Hola');
  });
}
