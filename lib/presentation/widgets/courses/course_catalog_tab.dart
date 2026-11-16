import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/courses_provider.dart';
import '../../screens/course_detail_screen.dart';
import '../prayer_requests/prayer_empty_error_view.dart';
import 'course_card.dart';

class CourseCatalogTab extends StatefulWidget {
  final int memberId;
  const CourseCatalogTab({super.key, required this.memberId});

  @override
  State<CourseCatalogTab> createState() => _CourseCatalogTabState();
}

class _CourseCatalogTabState extends State<CourseCatalogTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoursesProvider>().loadCatalog(widget.memberId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CoursesProvider>();
    final levels = [
      (null, context.tr('Todos')),
      ('basic', context.tr('Básico')),
      ('intermediate', context.tr('Intermedio')),
      ('advanced', context.tr('Avanzado')),
    ];

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              for (final l in levels) ...[
                ChoiceChip(
                  label: Text(l.$2),
                  selected: p.levelFilter == l.$1,
                  onSelected: (_) =>
                      p.loadCatalog(widget.memberId, level: l.$1),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        Expanded(child: _body(context, p)),
      ],
    );
  }

  Widget _body(BuildContext context, CoursesProvider p) {
    if (p.catalogLoading) return const Center(child: CircularProgressIndicator());
    if (p.catalogError != null) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: p.catalogError!,
        actionLabel: 'Reintentar',
        onAction: () => p.loadCatalog(widget.memberId, level: p.levelFilter),
      );
    }
    if (p.catalog.isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: Icons.school_outlined,
        title: context.tr('No hay cursos disponibles'),
        subtitle: context.tr('Pronto publicaremos nuevos cursos bíblicos.'),
      );
    }
    return RefreshIndicator(
      color: LuminaFaithDesignSystem.primary,
      onRefresh: () => p.loadCatalog(widget.memberId, level: p.levelFilter),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: p.catalog.length,
        itemBuilder: (ctx, idx) {
          final course = p.catalog[idx];
          return CourseCard(
            course: course,
            onTap: () => Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(
                  value: p,
                  child: CourseDetailScreen(courseId: course.id, memberId: widget.memberId),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
