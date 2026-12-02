import 'package:material_ui/material_ui.dart';

/// A pill of the filter row: gray when idle, green when it holds a filter.
class SongFilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  const SongFilterChip({
    super.key,
    required this.label,
    required this.onTap,
    this.active = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = !enabled
        ? cs.onSurfaceVariant.withValues(alpha: 0.5)
        : active
        ? cs.onPrimaryContainer
        : cs.onSurface;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: active,
      child: Material(
        color: active ? cs.primaryContainer : cs.surfaceContainer,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: enabled ? onTap : null,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: fg,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
