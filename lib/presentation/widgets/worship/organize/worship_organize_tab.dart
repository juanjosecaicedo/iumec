import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../providers/worship_organize_provider.dart';
import 'worship_organize_view.dart';

/// The "Organizar" tab: provides its state and shows the panel.
class WorshipOrganizeTab extends StatelessWidget {
  const WorshipOrganizeTab({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: sl<WorshipOrganizeProvider>(),
    child: const WorshipOrganizeView(),
  );
}
