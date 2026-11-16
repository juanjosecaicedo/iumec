import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../../domain/entities/church.dart';
import '../../domain/usecases/get_churches_paged_usecase.dart';
import '../providers/church_selector_provider.dart';
import 'church_avatar.dart';

import '../../core/l10n/app_strings.dart';
class ChurchSelectorField extends StatefulWidget {
  final String? initialValue;
  final String? initialName;
  final ValueChanged<String?>? onChanged;
  final ValueChanged<String?>? onNameChanged;
  final FormFieldValidator<String>? validator;
  final String labelText;
  final String placeholderText;
  final bool allowClear;
  final String allChurchesLabel;
  final Set<int>? allowedChurchIds;

  const ChurchSelectorField({
    super.key,
    this.initialValue,
    this.initialName,
    this.onChanged,
    this.onNameChanged,
    this.validator,
    this.labelText = 'Iglesia local *',
    this.placeholderText = 'Toca para seleccionar...',
    this.allowClear = false,
    this.allChurchesLabel = 'Todas las sedes',
    this.allowedChurchIds,
  });

  @override
  State<ChurchSelectorField> createState() => _ChurchSelectorFieldState();
}

class _ChurchSelectorFieldState extends State<ChurchSelectorField> {
  final _fieldKey = GlobalKey<FormFieldState<String>>();
  late final ChurchSelectorProvider _provider;
  String? _selectedName;

  @override
  void initState() {
    super.initState();
    _selectedName = widget.initialName;
    _provider = ChurchSelectorProvider(sl<GetChurchesPagedUseCase>());
  }

  @override
  void didUpdateWidget(covariant ChurchSelectorField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      if (widget.initialValue == null) {
        _selectedName = null;
      } else if (widget.initialName != null) {
        _selectedName = widget.initialName;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _fieldKey.currentState?.value != widget.initialValue) {
          _fieldKey.currentState?.didChange(widget.initialValue);
        }
      });
    } else if (widget.initialName != oldWidget.initialName &&
        widget.initialName != null) {
      _selectedName = widget.initialName;
    }
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  void _clearSelection(FormFieldState<String> fieldState) {
    setState(() => _selectedName = null);
    fieldState.didChange(null);
    widget.onChanged?.call(null);
    widget.onNameChanged?.call(null);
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
          allowClear: widget.allowClear,
          allChurchesLabel: widget.allChurchesLabel,
          allowedChurchIds: widget.allowedChurchIds,
          onClearSelected: widget.allowClear
              ? () {
                  _clearSelection(fieldState);
                  Navigator.pop(ctx);
                }
              : null,
          onSelected: (church) {
            setState(() => _selectedName = church.name);
            fieldState.didChange(church.id);
            widget.onChanged?.call(church.id);
            widget.onNameChanged?.call(church.name);
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: _fieldKey,
      initialValue: widget.initialValue,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: widget.validator,
      builder: (fieldState) {
        final displayName = fieldState.value != null ? _selectedName : null;
        final canClear = widget.allowClear && fieldState.value != null;
        return InkWell(
          borderRadius: BorderRadius.circular(
            LuminaFaithDesignSystem.radiusDefault,
          ),
          onTap: () => _openSelector(fieldState),
          child: InputDecorator(
            decoration: LuminaFaithDesignSystem.fieldDecoration(
              label: context.tr(widget.labelText),
              icon: Icons.home_work_outlined,
              suffixIcon: canClear
                  ? IconButton(
                      tooltip: context.tr('Limpiar selección'),
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => _clearSelection(fieldState),
                    )
                  : const Icon(Icons.search_outlined),
              errorText: fieldState.errorText,
            ),
            child: displayName == null
                ? Text(
                    context.tr(widget.placeholderText),
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  )
                : Text(
                    displayName,
                    style: Theme.of(context).textTheme.bodyMedium!,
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
  final bool allowClear;
  final String allChurchesLabel;
  final VoidCallback? onClearSelected;
  final Set<int>? allowedChurchIds;

  const _ChurchSelectorSheet({
    required this.onSelected,
    this.allowClear = false,
    this.allChurchesLabel = 'Todas las sedes',
    this.onClearSelected,
    this.allowedChurchIds,
  });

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
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                context.tr('Seleccionar Iglesia'),
                style: Theme.of(context).textTheme.headlineSmall!,
              ),
            ),
            // Search field
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: LuminaFaithDesignSystem.fieldDecoration(
                  hint: context.tr('Buscar iglesia por nombre...'),
                  icon: Icons.search_outlined,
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

                  final allowed = widget.allowedChurchIds;
                  final churches = (allowed != null && allowed.isNotEmpty)
                      ? provider.churches.where((c) {
                          final id = int.tryParse(c.id);
                          return id != null && allowed.contains(id);
                        }).toList()
                      : provider.churches;

                  if (churches.isEmpty &&
                      provider.hasMore &&
                      !provider.isLoadingMore &&
                      provider.error == null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) provider.loadMore();
                    });
                    return const Center(child: CircularProgressIndicator());
                  }

                  final showAllOption =
                      widget.allowClear &&
                      widget.onClearSelected != null &&
                      _searchCtrl.text.trim().isEmpty;

                  if (churches.isEmpty && !showAllOption) {
                    return _EmptyView(
                      query: _searchCtrl.text,
                      onClear: () {
                        _searchCtrl.clear();
                        provider.search('');
                      },
                    );
                  }

                  final headerOffset = showAllOption ? 1 : 0;
                  final itemCount =
                      headerOffset +
                      churches.length +
                      (provider.hasMore ? 1 : 0);

                  return NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: itemCount,
                      itemBuilder: (ctx, i) {
                        if (showAllOption && i == 0) {
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 20,
                              backgroundColor: LuminaFaithDesignSystem.primary
                                  .withValues(alpha: 0.12),
                              child: const Icon(
                                Icons.domain_outlined,
                                color: LuminaFaithDesignSystem.primary,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              context.tr(widget.allChurchesLabel),
                              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w700,
                                color: LuminaFaithDesignSystem.primary,
                              ),
                            ),
                            subtitle: Text(
                              context.tr('Ver estadísticas consolidadas'),
                              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                            onTap: widget.onClearSelected,
                          );
                        }

                        final churchIndex = i - headerOffset;
                        if (churchIndex == churches.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }
                        final church = churches[churchIndex];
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

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (church.city != null) church.city!,
      if (church.state != null) church.state!,
    ].join(', ');

    Color parseColor() {
      try {
        final hex = church.color?.replaceAll('#', '') ?? '2A6C00';
        return Color(int.parse('FF$hex', radix: 16));
      } catch (_) {
        return LuminaFaithDesignSystem.primary;
      }
    }

    return ListTile(
      leading: ChurchAvatar(
        churchName: church.name,
        logoUrl: church.logoUrl,
        backgroundColor: parseColor(),
        radius: 20,
        fontSize: 16,
        showShadow: false,
      ),
      title: Text(
        church.name,
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          : null,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          church.typeLabel,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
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
              style: Theme.of(context).textTheme.bodyMedium!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('Reintentar')),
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
            Opacity(
              opacity: 0.5,
              child: const ClipOval(
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Image(
                    image: AssetImage('assets/logo.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              query.isEmpty
                  ? context.tr('No hay iglesias disponibles')
                  : '${context.tr('Sin resultados para')} "$query"',
              style: Theme.of(context).textTheme.bodyMedium!,
              textAlign: TextAlign.center,
            ),
            if (query.isNotEmpty) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onClear,
                child: Text(context.tr('Limpiar búsqueda')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
