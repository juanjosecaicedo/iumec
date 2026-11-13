import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/di/injection.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';
import '../providers/church_selector_provider.dart';
import '../widgets/churches/churches_content.dart';

class ChurchesScreen extends StatefulWidget {
  const ChurchesScreen({super.key});

  @override
  State<ChurchesScreen> createState() => _ChurchesScreenState();
}

class _ChurchesScreenState extends State<ChurchesScreen> {
  late final ChurchSelectorProvider _provider;
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _provider = ChurchSelectorProvider(sl<GetChurchesPagedUseCase>());
    _scrollCtrl.addListener(_onScroll);
    _provider.initialize();
  }

  @override
  void dispose() {
    _provider.dispose();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 300) {
      _provider.loadMore();
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _provider.search(query);
    });
  }

  Future<void> _onRefresh() => _provider.initialize();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) => RefreshIndicator(
        onRefresh: _onRefresh,
        child: ChurchesContent(
          scrollController: _scrollCtrl,
          provider: _provider,
          searchController: _searchCtrl,
          onSearchChanged: _onSearchChanged,
        ),
      ),
    );
  }
}
