import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/team_people_provider.dart';
import '../prayer_requests/prayer_empty_error_view.dart';
import 'channel_people_section.dart';
import 'team_info_header.dart';

class TeamInfoBody extends StatelessWidget {
  final TeamPeopleProvider provider;
  final String name;
  final String? churchName;
  final String? notice;
  final bool editablePeople;
  final VoidCallback onRetry;
  final VoidCallback onAdd;
  final ValueChanged<ChannelPerson> onRemove;
  final Widget? photo;

  const TeamInfoBody({
    super.key,
    required this.provider,
    required this.name,
    required this.churchName,
    required this.notice,
    this.editablePeople = true,
    required this.onRetry,
    required this.onAdd,
    required this.onRemove,
    this.photo,
  });

  @override
  Widget build(BuildContext context) {
    final me = context.read<MemberSessionProvider>().profile?.id ?? 0;
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final people = provider.people;
        if (people == null) {
          if (provider.error == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return PrayerEmptyOrErrorView(
            icon: Icons.error_outline,
            title: context.tr('No se pudo cargar el equipo'),
            subtitle: context.tr(provider.error!),
            actionLabel: 'Reintentar',
            onAction: onRetry,
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            TeamInfoHeader(
              name: name,
              churchName: churchName,
              count: people.count,
              notice: notice,
              onAdd: people.canManage && editablePeople ? onAdd : null,
              photo: photo,
            ),
            ChannelPeopleSection(
              title: context.tr('Líderes'),
              people: people.leaders,
              memberId: me,
              emptyText: context.tr('Este equipo aún no tiene líder.'),
            ),
            ChannelPeopleSection(
              title: context.tr('Integrantes'),
              people: people.members,
              memberId: me,
              emptyText: context.tr('Aún no hay integrantes.'),
              onRemove:
                  people.canManage && editablePeople && !provider.removing
                  ? onRemove
                  : null,
            ),
            if (people.readers.isNotEmpty)
              ChannelPeopleSection(
                title: context.tr('También leen este canal'),
                note: context.tr(
                  'Personas de la administración con permiso para ver los canales de equipos.',
                ),
                people: people.readers,
                memberId: me,
              ),
          ],
        );
      },
    );
  }
}
