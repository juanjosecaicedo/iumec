import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import '../../../domain/usecases/get_churches_paged_usecase.dart';
import '../../providers/church_selector_provider.dart';
import 'registration_church_list.dart';

/// Searchable list of churches (paged from the API) to pick the member's
/// local church.
class RegistrationChurchPicker extends StatefulWidget {
  final String? selectedId;
  final ValueChanged<Church> onSelected;

  const RegistrationChurchPicker({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  State<RegistrationChurchPicker> createState() =>
      _RegistrationChurchPickerState();
}

class _RegistrationChurchPickerState extends State<RegistrationChurchPicker> {
  late final ChurchSelectorProvider _provider;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _provider = ChurchSelectorProvider(sl<GetChurchesPagedUseCase>())
      ..initialize();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _provider.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => _provider.search(q),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('field_church_search'),
          onChanged: _onSearch,
          textInputAction: TextInputAction.search,
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            hint: context.tr('Buscar sede o ciudad'),
            icon: Icons.search,
            context: context,
          ),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: _provider,
          builder: (context, _) => RegistrationChurchList(
            provider: _provider,
            selectedId: widget.selectedId,
            onSelected: widget.onSelected,
          ),
        ),
      ],
    );
  }
}
