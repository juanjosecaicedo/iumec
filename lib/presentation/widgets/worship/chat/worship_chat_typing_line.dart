import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// "Ana está escribiendo…" over the message field while others write.
class WorshipChatTypingLine extends StatelessWidget {
  /// Who writes: a name, or null when it is not known.
  final List<String?> typers;

  const WorshipChatTypingLine({super.key, required this.typers});

  String _text(BuildContext context) {
    final names = typers.whereType<String>().map((n) => n.split(' ').first);
    if (typers.length > 1) {
      return context.tr('Varias personas están escribiendo…');
    }
    if (names.isEmpty) return context.tr('Escribiendo…');
    return context.tr('{name} está escribiendo…').replaceAll('{name}', names.first);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedSize(
      duration: const Duration(milliseconds: 150),
      alignment: Alignment.bottomLeft,
      child: typers.isEmpty
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Row(
                  children: [
                    Icon(Icons.more_horiz, size: 18, color: cs.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _text(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
