import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../../domain/entities/church.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';
import '../providers/church_selector_provider.dart';

class ChurchSelectorField extends StatefulWidget {
  final String? initialValue;
  final ValueChanged<String?>? onChanged;
  final FormFieldValidator<String>? validator;
  final String labelText;

  const ChurchSelectorField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.validator,
    this.labelText = 'Iglesia local *',
  });

  @override
  State<ChurchSelectorField> createState() => _ChurchSelectorFieldState();
}

class _ChurchSelectorFieldState extends State<ChurchSelectorField> {
  late final ChurchSelectorProvider _provider;
  String? _selectedName;

  @override
  void initState() {
    super.initState();
    _provider = ChurchSelectorProvider(sl<GetChurchesPagedUseCase>());
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  void _openSelector(FormFieldState<String> fieldState) {
    // Fire-and-forget: provider notifies listeners as data arrives
    unawaited(_provider.initialize());
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => ChangeNotifierProvider<ChurchSelectorProvider>.value(
        value: _provider,
        child: _ChurchSelectorSheet(
          onSelected: (church) {
            setState(() => _selectedName = church.name);
            fieldState.didChange(church.id);
            widget.onChanged?.call(church.id);
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.initialValue,
      validator: widget.validator,
      builder: (fieldState) {
        final displayName = fieldState.value != null ? _selectedName : null;
        return InkWell(
          borderRadius: BorderRadius.circular(
            LuminaFaithDesignSystem.radiusDefault,
          ),
          onTap: () => _openSelector(fieldState),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: widget.labelText,
              prefixIcon: const Icon(Icons.church_outlined),
              suffixIcon: const Icon(Icons.search_outlined),
              errorText: fieldState.errorText,
              border: const OutlineInputBorder(),
            ),
            child: displayName == null
                ? Text(
                    'Toca para seleccionar...',
                    style: LuminaFaithDesignSystem.bodyMd.copyWith(
                      color: LuminaFaithDesignSystem.onSurfaceVariant,
                    ),
                  )
                : Text(
                    displayName,
                    style: LuminaFaithDesignSystem.bodyMd,
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
        );
      },
    );
  }
}

// ─── Bottom sheet ─────────────────────────────────────────────────────────────

class _ChurchSelectorSheet extends StatefulWidget {
  final ValueChanged<Church> onSelected;

  const _ChurchSelectorSheet({required this.onSelected});

  @override
  State<_ChurchSelectorSheet> createState() => _ChurchSelectorSheetState();
}

class _ChurchSelectorSheetState extends State<_ChurchSelectorSheet> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<ChurchSelectorProvider>().search(query);
      }
    });
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification) {
      final m = notification.metrics;
      if (m.pixels >= m.maxScrollExtent - 250) {
        context.read<ChurchSelectorProvider>().loadMore();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (ctx, scrollCtrl) {
        return Column(
          children: [
            // Drag handle
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Seleccionar Iglesia',
                style: LuminaFaithDesignSystem.headlineSm,
              ),
            ),
            // Search field
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Buscar iglesia por nombre...',
                  prefixIcon: Icon(Icons.search_outlined),
                  border: OutlineInputBorder(),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
            const Divider(height: 1),
            // List
            Expanded(
              child: Consumer<ChurchSelectorProvider>(
                builder: (ctx, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null && provider.churches.isEmpty) {
                    return _ErrorView(
                      message: provider.error!,
                      onRetry: provider.retry,
                    );
                  }

                  if (provider.churches.isEmpty) {
                    return _EmptyView(
                      query: _searchCtrl.text,
                      onClear: () {
                        _searchCtrl.clear();
                        provider.search('');
                      },
                    );
                  }

                  final itemCount =
                      provider.churches.length + (provider.hasMore ? 1 : 0);

                  return NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: itemCount,
                      itemBuilder: (ctx, i) {
                        if (i == provider.churches.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }
                        final church = provider.churches[i];
                        return _ChurchTile(
                          church: church,
                          onTap: () => widget.onSelected(church),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Church list tile ─────────────────────────────────────────────────────────

class _ChurchTile extends StatelessWidget {
  final Church church;
  final VoidCallback onTap;

  const _ChurchTile({required this.church, required this.onTap});

  Color get _dotColor {
    final raw = church.color;
    if (raw == null) return LuminaFaithDesignSystem.primary;
    try {
      return Color(int.parse(raw.replaceFirst('#', '0xFF')));
    } catch (_) {
      return LuminaFaithDesignSystem.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (church.city != null) church.city!,
      if (church.state != null) church.state!,
    ].join(', ');

    return ListTile(
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: _dotColor.withValues(alpha: 0.15),
        child: Icon(Icons.church_outlined, color: _dotColor, size: 20),
      ),
      title: Text(
        church.name,
        style: LuminaFaithDesignSystem.bodyMd.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.onSurfaceVariant,
              ),
            )
          : null,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          church.typeLabel,
          style: LuminaFaithDesignSystem.bodySm.copyWith(
            color: LuminaFaithDesignSystem.onSurfaceVariant,
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}

// ─── Error / empty states ─────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_outlined,
              size: 48,
              color: LuminaFaithDesignSystem.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: LuminaFaithDesignSystem.bodyMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String query;
  final VoidCallback onClear;

  const _EmptyView({required this.query, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.church_outlined,
              size: 48,
              color: LuminaFaithDesignSystem.outlineVariant,
            ),
            const SizedBox(height: 12),
            Text(
              query.isEmpty
                  ? 'No hay iglesias disponibles'
                  : 'Sin resultados para "$query"',
              style: LuminaFaithDesignSystem.bodyMd,
              textAlign: TextAlign.center,
            ),
            if (query.isNotEmpty) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onClear,
                child: const Text('Limpiar búsqueda'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
