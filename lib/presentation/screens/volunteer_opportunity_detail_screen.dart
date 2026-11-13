import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/volunteer_opportunity_detail_provider.dart';
import '../widgets/volunteer_opportunity_detail/opportunity_detail_body.dart';
import '../widgets/volunteer_opportunity_detail/opportunity_detail_error_view.dart';
import '../widgets/volunteer_opportunity_detail/opportunity_enroll_action.dart';

class VolunteerOpportunityDetailScreen extends StatefulWidget {
  final int opportunityId;
  final int memberId;
  final VoidCallback? onEnrolled;

  const VolunteerOpportunityDetailScreen({
    super.key,
    required this.opportunityId,
    required this.memberId,
    this.onEnrolled,
  });

  @override
  State<VolunteerOpportunityDetailScreen> createState() =>
      _VolunteerOpportunityDetailScreenState();
}

class _VolunteerOpportunityDetailScreenState
    extends State<VolunteerOpportunityDetailScreen> {
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<VolunteerOpportunityDetailProvider>().load(
        id: widget.opportunityId,
        memberId: widget.memberId,
      ),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VolunteerOpportunityDetailProvider>();
    return Scaffold(
      appBar: buildOpportunityDetailAppBar(context),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(VolunteerOpportunityDetailProvider provider) {
    if (provider.status == DetailStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.status == DetailStatus.error) {
      return OpportunityDetailErrorView(
        message: provider.error ?? 'Error desconocido.',
        onRetry: () => context.read<VolunteerOpportunityDetailProvider>().load(
          id: widget.opportunityId,
          memberId: widget.memberId,
        ),
      );
    }
    final o = provider.opportunity;
    if (o == null) return const SizedBox();
    return OpportunityDetailBody(
      opportunity: o,
      notesController: _notesController,
      onEnroll: () => enrollInOpportunity(
        context,
        memberId: widget.memberId,
        opportunityId: widget.opportunityId,
        notes: _notesController.text,
        onEnrolled: widget.onEnrolled,
      ),
      enrolling: provider.status == DetailStatus.enrolling,
    );
  }
}
