import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/courses_provider.dart';
import '../../screens/course_certificate_screen.dart';
import '../../screens/course_detail_screen.dart';
import '../prayer_requests/prayer_empty_error_view.dart';
import 'course_enrollment_card.dart';

class MyCoursesTab extends StatefulWidget {
  final int memberId;
  const MyCoursesTab({super.key, required this.memberId});

  @override
  State<MyCoursesTab> createState() => _MyCoursesTabState();
}

class _MyCoursesTabState extends State<MyCoursesTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoursesProvider>().loadEnrollments(widget.memberId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CoursesProvider>();
    if (p.enrollLoading) return const Center(child: CircularProgressIndicator());
    if (p.enrollError != null) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: p.enrollError!,
        actionLabel: 'Reintentar',
        onAction: () => p.loadEnrollments(widget.memberId),
      );
    }
    if (p.enrollments.isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: Icons.bookmark_border,
        title: context.tr('Aún no estás inscrito'),
        subtitle: context.tr('Explora el catálogo para inscribirte en un curso.'),
      );
    }
    return RefreshIndicator(
      color: LuminaFaithDesignSystem.primary,
      onRefresh: () => p.loadEnrollments(widget.memberId),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: p.enrollments.length,
        itemBuilder: (ctx, idx) {
          final e = p.enrollments[idx];
          return CourseEnrollmentCard(
            enrollment: e,
            onOpenCourse: () => Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(
                  value: p,
                  child: CourseDetailScreen(
                    courseId: e.courseId,
                    memberId: widget.memberId,
                  ),
                ),
              ),
            ),
            onOpenCertificate: e.certificate == null
                ? null
                : () => Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(
                          value: p,
                          child: CourseCertificateScreen(
                            enrollmentId: e.id,
                            memberId: widget.memberId,
                          ),
                        ),
                      ),
                    ),
          );
        },
      ),
    );
  }
}
