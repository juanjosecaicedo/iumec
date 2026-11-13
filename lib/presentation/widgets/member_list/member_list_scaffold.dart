import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'member_list_app_bar.dart';

class MemberListScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String fabHeroTag;
  final VoidCallback onLogout;
  final VoidCallback onAdd;
  final Widget body;

  const MemberListScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.fabHeroTag,
    required this.onLogout,
    required this.onAdd,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MemberListAppBar(
        title: title,
        subtitle: subtitle,
        onLogout: onLogout,
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: fabHeroTag,
        onPressed: onAdd,
        backgroundColor: LuminaFaithDesignSystem.primaryContainer,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: body,
    );
  }
}
