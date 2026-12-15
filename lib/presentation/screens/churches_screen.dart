import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';
import '../providers/church_selector_provider.dart';
import '../providers/churches_directory_provider.dart';
import '../widgets/churches/churches_content.dart';

/// The "Sedes" tab: every church as a list, a map, or both side by side on
/// wide windows, sorted by distance once the member's location is known.
class ChurchesScreen extends StatefulWidget {
  const ChurchesScreen({super.key});

  @override
  State<ChurchesScreen> createState() => _ChurchesScreenState();
}

class _ChurchesScreenState extends State<ChurchesScreen> {
  late final ChurchSelectorProvider _provider;
  late final ChurchesDirectoryProvider _directory;
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _provider = ChurchSelectorProvider(sl<GetChurchesPagedUseCase>());
    _directory = sl<ChurchesDirectoryProvider>()..init();
    _load();
  }

  // There are a few dozen churches: the map and the distance sort need them
  // all, so every page is loaded up front.
  Future<void> _load() async {
    await _provider.initialize();
    await _provider.loadAll();
  }

  @override
  void dispose() {
    _provider.dispose();
    _directory.dispose();
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      await _provider.search(query);
      await _provider.loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _provider),
        ChangeNotifierProvider.value(value: _directory),
      ],
      child: ChurchesContent(
        searchController: _searchCtrl,
        onSearchChanged: _onSearchChanged,
        onRefresh: _load,
      ),
    );
  }
}
