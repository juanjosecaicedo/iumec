import 'dart:math' as math;
import 'dart:ui' show ImageFilter, TileMode;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import 'story_frame_card.dart';
import 'story_nav_button.dart';

/// Phones get the story full screen. From tablet width up it becomes a
/// centered 9:16 card over a blurred copy of its background, with arrows,
/// a close button and ← → / Esc keys, so it never stretches across a PC.
/// Taps on the backdrop go to the previous (left half) or next story.
class StoryWideFrame extends StatelessWidget {
  final Widget story;
  final Widget backdrop;
  final bool canGoBack;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onClose;

  const StoryWideFrame({
    super.key,
    required this.story,
    required this.backdrop,
    required this.canGoBack,
    required this.onPrevious,
    required this.onNext,
    required this.onClose,
  });

  static const double _nav = 48, _gap = 20, _pad = 24;

  /// Whether a window of [width] shows the story as a centered card.
  static bool isWide(double width) => width >= LuminaFaithDesignSystem.compactBreakpoint;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): onPrevious,
        const SingleActivator(LogicalKeyboardKey.arrowRight): onNext,
        const SingleActivator(LogicalKeyboardKey.escape): onClose,
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(builder: (context, c) {
          if (!isWide(c.maxWidth)) return story;
          final cardW = math.min((c.maxHeight - _pad * 2) * 9 / 16, c.maxWidth - (_nav + _gap + _pad) * 2);
          return Stack(
            fit: StackFit.expand,
            children: [
              ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60, tileMode: TileMode.decal),
                child: backdrop,
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => d.localPosition.dx < c.maxWidth / 2 ? onPrevious() : onNext(),
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.55)),
              ),
              Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  StoryNavButton(icon: LucideIcons.chevronLeft, tooltip: context.tr('Historia anterior'), onTap: canGoBack ? onPrevious : null),
                  const SizedBox(width: _gap),
                  StoryFrameCard(width: cardW, child: story),
                  const SizedBox(width: _gap),
                  StoryNavButton(icon: LucideIcons.chevronRight, tooltip: context.tr('Historia siguiente'), onTap: onNext),
                ]),
              ),
              Positioned(
                top: 20,
                right: 20,
                child: SafeArea(child: StoryNavButton(icon: LucideIcons.x, tooltip: context.tr('Cerrar'), onTap: onClose)),
              ),
            ],
          );
        }),
      ),
    );
  }
}
