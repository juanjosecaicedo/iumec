import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_purchases_provider.dart';
import '../../providers/member_session_provider.dart';
import '../document_lookup_screen.dart';
import 'my_purchases_screen.dart';

/// Entry to "Mis apartados": asks who the member is, then shows their orders.
class MyPurchasesShellScreen extends StatelessWidget {
  const MyPurchasesShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    if (!session.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!session.isIdentified) {
      return DocumentLookupScreen(
        session: session,
        title: context.tr('Mis apartados'),
        subtitle: context.tr('Ingresa tu número de documento para ver lo que apartaste.'),
      );
    }
    final memberId = session.profile!.id;
    return ChangeNotifierProvider(
      key: ValueKey(memberId),
      create: (_) => sl<MemberPurchasesProvider>()..load(memberId),
      child: MyPurchasesScreen(memberId: memberId),
    );
  }
}
