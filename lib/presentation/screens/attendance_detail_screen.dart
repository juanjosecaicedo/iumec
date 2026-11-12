import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/attendance_detail_provider.dart';
import '../widgets/attendance_detail/attendance_detail_content.dart';
import '../widgets/attendance_detail/attendance_detail_error_view.dart';

class AttendanceDetailScreen extends StatefulWidget {
  final int attendanceId;
  final int memberId;

  const AttendanceDetailScreen({
    super.key,
    required this.attendanceId,
    required this.memberId,
  });

  @override
  State<AttendanceDetailScreen> createState() => _AttendanceDetailScreenState();
}

class _AttendanceDetailScreenState extends State<AttendanceDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceDetailProvider>().load(
        id: widget.attendanceId,
        memberId: widget.memberId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttendanceDetailProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Detalle de asistencia',
          style: LuminaFaithDesignSystem.headlineSm.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: LuminaFaithDesignSystem.cardBorderColor,
            height: 1,
          ),
        ),
      ),
      body: switch (provider.status) {
        AttendanceDetailStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        AttendanceDetailStatus.error => AttendanceDetailErrorView(
          error: provider.error,
          onRetry: () => context.read<AttendanceDetailProvider>().load(
            id: widget.attendanceId,
            memberId: widget.memberId,
          ),
        ),
        _ =>
          provider.attendance == null
              ? const SizedBox.shrink()
              : AttendanceDetailContent(attendance: provider.attendance!),
      },
    );
  }
}
