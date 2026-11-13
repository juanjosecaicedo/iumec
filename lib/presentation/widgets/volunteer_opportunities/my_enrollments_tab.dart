import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/my_volunteer_enrollments_provider.dart';
import 'enrollment_cancel_action.dart';
import 'enrollment_card.dart';
import 'volunteer_empty_state.dart';
import 'volunteer_error_state.dart';

import '../../../core/l10n/app_strings.dart';
class MyEnrollmentsTab extends StatefulWidget {
  final int Function() memberIdOf;
  const MyEnrollmentsTab({super.key, required this.memberIdOf});

  @override
  State<MyEnrollmentsTab> createState() => _MyEnrollmentsTabState();
}

class _MyEnrollmentsTabState extends State<MyEnrollmentsTab> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<MyVolunteerEnrollmentsProvider>().loadMore(
        widget.memberIdOf(),
      );
    }
  }

  Future<void> _refresh() => context
      .read<MyVolunteerEnrollmentsProvider>()
      .refresh(widget.memberIdOf());

  @override
  Widget build(BuildContext context) {
    final list = context.watch<MyVolunteerEnrollmentsProvider>();
    if (list.loading) return const Center(child: CircularProgressIndicator());
    if (list.error != null && list.items.isEmpty) {
      return VolunteerErrorState(message: list.error!, onRetry: _refresh);
    }
    if (list.isEmpty) {
      return VolunteerEmptyState(
        icon: Icons.assignment_outlined,
        title: context.tr('Aún no tienes vinculaciones'),
        subtitle: context.tr('Explora las oportunidades disponibles para vincularte.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        itemCount: list.items.length + (list.hasMore ? 1 : 0),
        itemBuilder: (ctx, i) {
          if (i >= list.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final e = list.items[i];
          return EnrollmentCard(
            enrollment: e,
            cancelling: list.cancelling,
            onCancel: () => cancelVolunteerEnrollment(
              context,
              enrollment: e,
              memberId: widget.memberIdOf(),
            ),
          );
        },
      ),
    );
  }
}
