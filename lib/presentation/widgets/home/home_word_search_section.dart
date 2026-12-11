import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/word_search_map_provider.dart';
import '../../screens/word_search/word_search_routes.dart';
import '../word_search/ws_home_card.dart';

/// The Bible word search on the home for identified members. Hidden until
/// there is at least one world, or when it fails to load.
class HomeWordSearchSection extends StatefulWidget {
  const HomeWordSearchSection({super.key});

  @override
  State<HomeWordSearchSection> createState() => _HomeWordSearchSectionState();
}

class _HomeWordSearchSectionState extends State<HomeWordSearchSection> {
  int? _lastMemberId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final memberId = context.watch<MemberSessionProvider>().profile?.id;
    if (memberId != _lastMemberId) {
      _lastMemberId = memberId;
      if (memberId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) sl<WordSearchMapProvider>().refresh();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_lastMemberId == null) return const SizedBox.shrink();

    return ChangeNotifierProvider<WordSearchMapProvider>.value(
      value: sl<WordSearchMapProvider>(),
      child: Consumer<WordSearchMapProvider>(builder: (context, provider, _) {
        final map = provider.map.value;
        if (map == null || (map.worlds.isEmpty && map.endless == null)) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: WsHomeCard(map: map, onOpen: () => openWordSearchMap(context)),
        );
      }),
    );
  }
}
