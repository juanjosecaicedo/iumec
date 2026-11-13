import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../design_system.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/news_detail_provider.dart';
import '../../providers/news_provider.dart';
import '../../widgets/news_card.dart';
import '../document_lookup_screen.dart';
import 'news_detail_screen.dart';

import '../../../core/l10n/app_strings.dart';
class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemberSessionProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();

    if (!session.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!session.isIdentified) {
      return DocumentLookupScreen(
        session: session,
        title: context.tr('Noticias y Novedades'),
        subtitle: context.tr(
          'Ingresa tu número de documento para ver las noticias y comunicados dirigidos a ti.',
        ),
      );
    }

    return const _NewsListView();
  }
}

class _NewsListView extends StatefulWidget {
  const _NewsListView();

  @override
  State<_NewsListView> createState() => _NewsListViewState();
}

class _NewsListViewState extends State<_NewsListView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    final session = context.read<MemberSessionProvider>();
    final profile = session.profile;
    if (profile != null) {
      context.read<NewsProvider>().loadFirst(
        memberId: profile.id,
        documentNumber: profile.documentNumber,
      );
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final session = context.read<MemberSessionProvider>();
      final profile = session.profile;
      if (profile != null) {
        context.read<NewsProvider>().loadMore(
          memberId: profile.id,
          documentNumber: profile.documentNumber,
        );
      }
    }
  }

  Future<void> _refresh() async {
    final session = context.read<MemberSessionProvider>();
    final profile = session.profile;
    if (profile != null) {
      await context.read<NewsProvider>().refresh(
        memberId: profile.id,
        documentNumber: profile.documentNumber,
      );
    }
  }

  void _onCategorySelected(String category) {
    final session = context.read<MemberSessionProvider>();
    final profile = session.profile;
    context.read<NewsProvider>().setCategory(
      category,
      memberId: profile?.id,
      documentNumber: profile?.documentNumber,
    );
  }

  void _onSearchSubmitted(String query) {
    final session = context.read<MemberSessionProvider>();
    final profile = session.profile;
    context.read<NewsProvider>().setSearchQuery(
      query,
      memberId: profile?.id,
      documentNumber: profile?.documentNumber,
    );
  }

  void _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.tr('Cambiar identificación')),
        content: Text(context.tr('¿Deseas salir y buscar otro número de documento?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancelar')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Salir')),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<NewsProvider>().reset();
      context.read<MemberSessionProvider>().clearSession();
    }
  }

  void _openDetail(int newsId) {
    final session = context.read<MemberSessionProvider>();
    final profile = session.profile;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => sl<NewsDetailProvider>(),
          child: NewsDetailScreen(
            newsId: newsId,
            memberId: profile?.id,
            documentNumber: profile?.documentNumber,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    final profile = session.profile;
    final newsProvider = context.watch<NewsProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: context.tr('Buscar noticias...'),
                  border: InputBorder.none,
                  hintStyle: TextStyle(fontSize: 16),
                ),
                onSubmitted: _onSearchSubmitted,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Noticias'),
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (profile != null)
                    Text(
                      profile.fullName,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            tooltip: _isSearching ? 'Cerrar búsqueda' : 'Buscar',
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _searchController.clear();
                  _onSearchSubmitted('');
                }
                _isSearching = !_isSearching;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: context.tr('Cambiar identificación'),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          // Category chips selector
          Container(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: newsProvider.categories.map((cat) {
                  final isSelected = newsProvider.selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: LuminaFaithDesignSystem.primary,
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerLow,
                      side: BorderSide(
                        color: isSelected
                            ? LuminaFaithDesignSystem.primary
                            : Theme.of(context).colorScheme.outlineVariant,
                      ),
                      onSelected: (_) => _onCategorySelected(cat),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(child: _buildBody(newsProvider)),
        ],
      ),
    );
  }

  Widget _buildBody(NewsProvider provider) {
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: LuminaFaithDesignSystem.error,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                provider.error!,
                style: Theme.of(context).textTheme.bodyLarge!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              ElevatedButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
                label: Text(context.tr('Reintentar')),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.primaryContainer.withValues(
                    alpha: 0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.newspaper,
                  size: 38,
                  color: LuminaFaithDesignSystem.primary,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                context.tr('No hay noticias disponibles'),
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              Text(
                context.tr('No se encontraron publicaciones en esta sección.'),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              TextButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
                label: Text(context.tr('Actualizar')),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        itemCount: provider.items.length + (provider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= provider.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            );
          }
          final item = provider.items[index];
          return NewsCard(news: item, onTap: () => _openDetail(item.id));
        },
      ),
    );
  }
}
