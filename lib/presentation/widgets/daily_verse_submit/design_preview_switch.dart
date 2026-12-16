import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'option_segments.dart';
import 'submit_texts.dart';
import 'verse_card_preview.dart';
import 'verse_story_preview.dart';

/// Live preview of the home card or the story, switchable.
class DesignPreviewSwitch extends StatefulWidget {
  const DesignPreviewSwitch({super.key});

  @override
  State<DesignPreviewSwitch> createState() => _DesignPreviewSwitchState();
}

class _DesignPreviewSwitchState extends State<DesignPreviewSwitch> {
  bool _story = false;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DailyVerseSubmitProvider>();
    final reference = submitReference(p);
    final byline = submitByline(p);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OptionSegments<bool>(
        options: [SegmentOption(false, context.tr('Tarjeta del inicio')), SegmentOption(true, context.tr('Historia'))],
        selected: _story,
        onChanged: (v) => setState(() => _story = v),
      ),
      const SizedBox(height: 14),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _story
            ? VerseStoryPreview(key: const ValueKey('story'), draft: p.draft, reference: reference, byline: byline, width: 200)
            : VerseCardPreview(key: const ValueKey('card'), draft: p.draft, reference: reference, byline: byline),
      ),
    ]);
  }
}
