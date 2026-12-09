import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import 'friend_candidate_row.dart';
import 'friend_labels.dart';

/// Search by name (church or whole network) and pick members to invite.
class FriendInviteSearch extends StatefulWidget {
  final bool network;
  final Set<int> selected;
  final Set<int> exclude;
  final String inviteLabel;
  final ValueChanged<FriendCandidate> onToggle;

  const FriendInviteSearch({
    super.key,
    required this.network,
    required this.selected,
    required this.exclude,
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
    final cs = Theme.of(context).colorScheme;
    final shown = _results.where((c) => !widget.exclude.contains(c.memberId)).toList();
    final where = widget.network ? context.tr('Buscando en toda la red') : context.tr('Buscando en tu iglesia');

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        onChanged: _onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: context.tr('Buscar miembros por nombre'),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        _q.trim().length < 2 ? where : '$where · ${FriendLabels.t(context, '{n} resultados', {'n': shown.length})}',
        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
      ),
      if (_searching) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
      for (final c in shown)
        FriendCandidateRow(
          candidate: c,
          selected: widget.selected.contains(c.memberId),
          inviteLabel: widget.inviteLabel,
          onToggle: () => widget.onToggle(c),
        ),
    ]);
  }
}
