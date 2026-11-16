import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/member_session_provider.dart';
import '../widgets/offerings/offering_certificate_tab.dart';
import '../widgets/offerings/offering_checkout_tab.dart';

class OfferingsScreen extends StatelessWidget {
  const OfferingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final memberId = context.watch<MemberSessionProvider>().profile!.id;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Diezmos y Ofrendas')),
          bottom: TabBar(
            labelColor: LuminaFaithDesignSystem.primary,
            indicatorColor: LuminaFaithDesignSystem.primary,
            tabs: [
              Tab(text: context.tr('Ofrendar')),
              Tab(text: context.tr('Certificado Anual')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            OfferingCheckoutTab(memberId: memberId),
            OfferingCertificateTab(memberId: memberId),
          ],
        ),
      ),
    );
  }
}
