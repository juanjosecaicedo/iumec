import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_session_provider.dart';
import '../document_lookup_screen.dart';
import 'news_list_view.dart';

/// News addressed to the member; asks who they are first.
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
      if (mounted) context.read<MemberSessionProvider>().init();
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

    return const NewsListView();
  }
}
