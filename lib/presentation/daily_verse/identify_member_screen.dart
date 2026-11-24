import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/member_session_provider.dart';
import '../screens/document_lookup_screen.dart';

/// Asks for the document number and pops `true` once the member is identified.
class IdentifyMemberScreen extends StatefulWidget {
  final String subtitle;

  const IdentifyMemberScreen({super.key, required this.subtitle});

  @override
  State<IdentifyMemberScreen> createState() => _IdentifyMemberScreenState();
}

class _IdentifyMemberScreenState extends State<IdentifyMemberScreen> {
  bool _popped = false;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    if (session.isIdentified && !_popped) {
      _popped = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop(true);
      });
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Identificarme'))),
      body: DocumentLookupScreen(
        session: session,
        title: context.tr('Identificarme'),
        subtitle: widget.subtitle,
      ),
    );
  }
}
