import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/courses_provider.dart';
import '../widgets/courses/course_detail_header.dart';
import '../widgets/courses/course_lesson_tile.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';
import 'course_certificate_screen.dart';
import 'course_lesson_detail_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final int courseId;
  final int memberId;
  const CourseDetailScreen({super.key, required this.courseId, required this.memberId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoursesProvider>().loadDetail(courseId: widget.courseId, memberId: widget.memberId);
    });
  }

  Future<void> _enroll(CoursesProvider p) async {
    final ok = await p.enroll(courseId: widget.courseId, memberId: widget.memberId);
    if (!mounted) return;
    final msg = ok ? context.tr('Inscripción exitosa') : (p.actionError ?? context.tr('No se pudo completar la inscripción.'));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openLesson(CoursesProvider p, int courseId, int lessonId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: p,
          child: CourseLessonDetailScreen(courseId: courseId, lessonId: lessonId, memberId: widget.memberId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CoursesProvider>();
    final c = p.selectedCourse;
    return Scaffold(
      appBar: AppBar(title: Text(c?.name ?? context.tr('Detalle del Curso'))),
      body: p.detailLoading
          ? const Center(child: CircularProgressIndicator())
          : p.detailError != null || c == null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.detailError ?? '',
                  actionLabel: 'Reintentar',
                  onAction: () => p.loadDetail(courseId: widget.courseId, memberId: widget.memberId),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    CourseDetailHeader(
                      course: c,
                      submitting: p.submitting,
                      onEnroll: () => _enroll(p),
                      onViewCertificate: c.enrollmentId == null
                          ? null
                          : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChangeNotifierProvider.value(
                                    value: p,
                                    child: CourseCertificateScreen(enrollmentId: c.enrollmentId!, memberId: widget.memberId),
                                  ),
                                ),
                              ),
                    ),
                    const SizedBox(height: 16),
                    Text(context.tr('Lecciones'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    for (final l in c.lessons)
                      CourseLessonTile(
                        lesson: l,
                        isEnrolled: c.isEnrolled,
                        isCompleted: c.completedLessonIds.contains(l.id),
                        isCompleting: p.completingLessonId == l.id,
                        onComplete: () => p.completeLesson(lessonId: l.id, courseId: c.id, memberId: widget.memberId),
                        onTap: () => _openLesson(p, c.id, l.id),
                      ),
                  ],
                ),
    );
  }
}
