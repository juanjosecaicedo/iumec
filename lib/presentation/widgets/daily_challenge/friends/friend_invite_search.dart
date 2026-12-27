import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import 'friend_candidate_row.dart';
import 'friend_input.dart';
import 'friend_labels.dart';

/// Search by name (church or whole network) and pick members to invite.
class FriendInviteSearch extends StatefulWidget {
  final bool network;
  final Set<int> selected;

  /// Already chosen on the other side: rivals, or the member's own team.
  final Set<int> exclude;
  final String excludeLabel;
  final Color tone;
  final String inviteLabel;
  final ValueChanged<FriendCandidate> onToggle;

  const FriendInviteSearch({
    super.key,
    required this.network,
    required this.selected,
    required this.exclude,
    required this.excludeLabel,
    required this.tone,
    required this.inviteLabel,
    required this.onToggle,
  });

  @override
  State<FriendInviteSearch> createState() => _FriendInviteSearchState();
}

class _FriendInviteSearchState extends State<FriendInviteSearch> {
  Timer? _debounce;
  List<FriendCandidate> _results = const [];
  bool _searching = false;
  String _q = '';

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() {
        _q = q;
        _searching = true;
      });
      final found = await context.read<FriendChallengeProvider>().search(q, network: widget.network);
      if (!mounted || q != _q) return;
      setState(() {
        _results = found;
        _searching = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final where = widget.network ? context.tr('Buscando en toda la red') : context.tr('Buscando en tu iglesia');

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        onChanged: _onChanged,
        textInputAction: TextInputAction.search,
        decoration: friendInput(context, context.tr('Buscar miembros por nombre'), icon: Icon(Icons.search, color: c.muted), focus: widget.tone, filled: false),
      ),
      const SizedBox(height: 8),
      Text(
        _q.trim().length < 2 ? where : '$where · ${FriendLabels.t(context, '{n} resultados', {'n': _results.length})}',
        style: GamePalette.text(13, color: c.muted),
      ),
      if (_searching) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
      for (final found in _results)
        FriendCandidateRow(
          candidate: found,
          pick: widget.selected.contains(found.memberId)
              ? FriendPick.picked
              : widget.exclude.contains(found.memberId)
                  ? FriendPick.elsewhere
                  : FriendPick.free,
          tone: widget.tone,
          inviteLabel: widget.inviteLabel,
          elsewhere: widget.excludeLabel,
          onToggle: () => widget.onToggle(found),
        ),
    ]);
  }
}
