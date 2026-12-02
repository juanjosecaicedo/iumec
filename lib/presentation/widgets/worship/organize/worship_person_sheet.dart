import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_conflict.dart';
import '../../../../domain/entities/worship_position.dart';
import '../../../providers/worship_schedule_editor_provider.dart';
import 'worship_conflict_footer.dart';
import 'worship_candidate.dart';
import 'worship_candidates.dart';
import 'worship_person_tile.dart';
import 'worship_sheet_frame.dart';

/// Chooses who serves in a position; asks before scheduling over a conflict.
class WorshipPersonSheet extends StatefulWidget {
  final WorshipPosition position;
  const WorshipPersonSheet({super.key, required this.position});

  @override
  State<WorshipPersonSheet> createState() => _PersonSheetState();
}

class _PersonSheetState extends State<WorshipPersonSheet> {
  WorshipCandidate? _chosen;
  WorshipConflict? _conflict;
  String? _error;

  /// Someone flagged by the availability list: warn first, schedule on demand.
  void _choose(WorshipCandidate c) {
    if (c.isAvailable) {
      _assign(c);
      return;
    }
    setState(() {
      _chosen = c;
      _error = null;
      _conflict = c.conflict;
    });
  }

  Future<void> _assign(WorshipCandidate c, {bool force = false}) async {
    final editor = context.read<WorshipScheduleEditorProvider>();
    setState(() {
      _chosen = c;
      _conflict = null;
      _error = null;
    });
    final out = await editor.assign(
      memberId: c.memberId,
      positionId: widget.position.id,
      teamId: c.teamId,
      force: force,
    );
    if (!mounted) return;
    if (out.ok) return Navigator.pop(context);
    setState(() {
      _conflict = out.conflicts.firstOrNull;
      _error = _conflict == null ? out.error : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<WorshipScheduleEditorProvider>();
    final list = worshipCandidatesFor(editor, widget.position.id);
    return WorshipSheetFrame(
      title: '${context.tr('Elegir para')} ${widget.position.name}',
      subtitle: 'Solo personas de los grupos de alabanza.',
      child: ListView(
        shrinkWrap: true,
        children: [
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(context.tr('No hay personas para elegir.')),
              ),
            ),
          for (final c in list)
            WorshipPersonTile(
              candidate: c,
              selected: _chosen == c,
              onTap: editor.busy ? null : () => _choose(c),
            ),
          WorshipConflictFooter(
            name: _chosen?.name,
            conflict: _conflict,
            error: _error,
            onOther: () => setState(() {
              _conflict = null;
              _chosen = null;
            }),
            onForce: () => _assign(_chosen!, force: true),
          ),
        ],
      ),
    );
  }
}
