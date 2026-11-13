import 'package:material_ui/material_ui.dart';
import 'package:phonecodes/phonecodes.dart';
import '../../../design_system.dart';

void showRegistrationCountryPicker(
  BuildContext context, {
  required Country selectedCountry,
  required ValueChanged<Country> onSelected,
}) {
  final searchCtrl = TextEditingController();
  var filtered = Countries.list;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: searchCtrl,
                autofocus: true,
                decoration: LuminaFaithDesignSystem.fieldDecoration(
                  hint: 'Buscar país...',
                  icon: Icons.search,
                ),
                onChanged: (q) {
                  final query = q.toLowerCase();
                  setModalState(() {
                    filtered = Countries.list
                        .where(
                          (c) =>
                              c.name.toLowerCase().contains(query) ||
                              c.dialCode.contains(query) ||
                              c.code.toLowerCase().contains(query),
                        )
                        .toList();
                  });
                },
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final country = filtered[i];
                  final isSelected = country == selectedCountry;
                  return ListTile(
                    leading: Text(
                      country.flag,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(country.name),
                    trailing: Text(
                      country.dialCode,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? LuminaFaithDesignSystem.primaryContainer
                            : null,
                      ),
                    ),
                    selected: isSelected,
                    onTap: () {
                      onSelected(country);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
