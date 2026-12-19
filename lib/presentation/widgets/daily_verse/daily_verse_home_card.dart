import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_verse.dart';
import 'daily_verse_home_card_content.dart';
import 'daily_verse_home_card_states.dart';

class DailyVerseHomeCard extends StatelessWidget {
  final DailyVerseToday? today;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final ValueChanged<DailyVerseToday> onOpenStory;

  const DailyVerseHomeCard({
    super.key,
    required this.today,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.onOpenStory,
  });

  @override
  Widget build(BuildContext context) {
    if (today != null && today!.isOptedOut) {
      return const SizedBox.shrink();
    }
    if (isLoading && today == null) {
      return const DailyVerseHomeLoadingCard();
    }
    if (error != null && today == null) {
      return DailyVerseHomeStatusCard(subtitle: error!, isError: true, onRetry: onRetry);
    }
    if (today != null && !today!.hasVerse) {
      return DailyVerseHomeStatusCard(
        subtitle: context.tr('Sin versículo programado para hoy.'),
      );
    }
    if (today == null || today!.verse == null) {
      return const SizedBox.shrink();
    }
    return DailyVerseHomeCardContent(
      state: today!,
      verse: today!.verse!,
      onOpenStory: onOpenStory,
    );
  }
}
