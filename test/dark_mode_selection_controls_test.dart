import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/design_system.dart';
import 'package:iumec/domain/entities/course.dart';
import 'package:iumec/presentation/widgets/courses/course_card.dart';
import 'package:iumec/presentation/widgets/courses/course_lesson_video_section.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('selection chip labels remain readable in both themes', (
    tester,
  ) async {
    for (final (mode, expectedTheme) in [
      (ThemeMode.light, LuminaFaithDesignSystem.themeData),
      (ThemeMode.dark, LuminaFaithDesignSystem.darkThemeData),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: LuminaFaithDesignSystem.themeData,
          darkTheme: LuminaFaithDesignSystem.darkThemeData,
          themeMode: mode,
          home: Scaffold(
            body: Wrap(
              children: [
                ChoiceChip(
                  label: const Text('Unselected'),
                  selected: false,
                  onSelected: (_) {},
                ),
                ChoiceChip(
                  label: const Text('Selected'),
                  selected: true,
                  onSelected: (_) {},
                ),
                ActionChip(label: const Text('Action'), onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Color? textColor(String label) {
        final styles = find
            .ancestor(
              of: find.text(label),
              matching: find.byType(DefaultTextStyle),
            )
            .evaluate()
            .map((element) => (element.widget as DefaultTextStyle).style.color)
            .whereType<Color>();
        return styles.firstOrNull;
      }

      final scheme = expectedTheme.colorScheme;
      expect(expectedTheme.chipTheme.labelStyle?.color, scheme.onSurface);
      expect(
        expectedTheme.chipTheme.secondaryLabelStyle?.color,
        scheme.primary,
      );
      expect(textColor('Unselected'), scheme.onSurface);
      expect(textColor('Selected'), scheme.primary);
      expect(textColor('Action'), scheme.onSurface);

      expect(
        _contrastRatio(
          scheme.onSurface,
          expectedTheme.chipTheme.backgroundColor!,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          scheme.primary,
          expectedTheme.chipTheme.secondarySelectedColor!,
        ),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('course video action has readable text in both themes', (
    tester,
  ) async {
    for (final (mode, expectedTheme) in [
      (ThemeMode.light, LuminaFaithDesignSystem.themeData),
      (ThemeMode.dark, LuminaFaithDesignSystem.darkThemeData),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: LuminaFaithDesignSystem.themeData,
          darkTheme: LuminaFaithDesignSystem.darkThemeData,
          themeMode: mode,
          home: Scaffold(
            body: CourseLessonVideoSection(
              lesson: const CourseLesson(
                id: 1,
                courseId: 1,
                name: 'Lesson',
                order: 1,
                videoUrl: 'https://example.com/video',
              ),
              onVideoStarted: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.style, isNull);
      final scheme = expectedTheme.colorScheme;
      final style = expectedTheme.filledButtonTheme.style!;
      expect(style.foregroundColor!.resolve({}), scheme.primary);
      expect(style.backgroundColor!.resolve({}), scheme.primaryContainer);
      expect(
        _contrastRatio(scheme.primary, scheme.primaryContainer),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('construction badge uses theme colors in both themes', (
    tester,
  ) async {
    for (final (mode, expectedTheme) in [
      (ThemeMode.light, LuminaFaithDesignSystem.themeData),
      (ThemeMode.dark, LuminaFaithDesignSystem.darkThemeData),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: LuminaFaithDesignSystem.themeData,
          darkTheme: LuminaFaithDesignSystem.darkThemeData,
          themeMode: mode,
          home: Scaffold(
            body: CourseCard(
              course: const Course(
                id: 1,
                churchId: 1,
                name: 'Course',
                level: 'beginner',
                status: 'published',
                isUnderConstruction: true,
              ),
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scheme = expectedTheme.colorScheme;
      final text = tester.widget<Text>(find.text('En construcción'));
      expect(text.style?.color, scheme.onSurfaceVariant);
      final badge = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('En construcción'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (badge.decoration as BoxDecoration).color,
        scheme.surfaceContainer,
      );
    }
  });
}

double _contrastRatio(Color first, Color second) {
  final light = math.max(first.computeLuminance(), second.computeLuminance());
  final dark = math.min(first.computeLuminance(), second.computeLuminance());
  return (light + 0.05) / (dark + 0.05);
}
