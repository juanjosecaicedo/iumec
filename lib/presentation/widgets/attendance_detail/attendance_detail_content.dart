import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/attendance.dart';
import 'attendance_detail_general_section.dart';
import 'attendance_detail_hero.dart';

class AttendanceDetailContent extends StatelessWidget {
  final Attendance attendance;
  const AttendanceDetailContent({super.key, required this.attendance});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AttendanceDetailHero(attendance: attendance),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AttendanceDetailGeneralSection(attendance: attendance),
          const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
        ],
      ),
    );
  }
}
