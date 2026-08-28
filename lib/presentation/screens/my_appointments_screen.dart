import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/appointment_detail_provider.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_appointments_provider.dart';
import '../providers/new_appointment_provider.dart';
import '../widgets/appointment_card.dart';
import '../../core/di/injection.dart';
import 'appointment_detail_screen.dart';
import 'new_appointment_screen.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadFirst());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int get _memberId => context.read<MemberSessionProvider>().profile!.id;

  void _loadFirst() {
    context.read<MyAppointmentsProvider>().loadFirst(_memberId);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<MyAppointmentsProvider>().loadMore(_memberId);
    }
  }

  Future<void> _refresh() =>
      context.read<MyAppointmentsProvider>().refresh(_memberId);

  void _openDetail(int appointmentId) {
    final listProvider = context.read<MyAppointmentsProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => sl<AppointmentDetailProvider>(),
          child: AppointmentDetailScreen(
            appointmentId: appointmentId,
            memberId: _memberId,
            onCancelled: (updated) => listProvider.replaceAppointment(updated),
          ),
        ),
      ),
    );
  }

  void _openNew() {
    final listProvider = context.read<MyAppointmentsProvider>();
    final memberId = _memberId;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => sl<NewAppointmentProvider>(),
          child: NewAppointmentScreen(
            memberId: memberId,
            onCreated: () => listProvider.refresh(memberId),
          ),
        ),
      ),
    );
  }

  void _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cambiar identificación'),
        content: const Text('¿Deseas salir y buscar otro número de documento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<MyAppointmentsProvider>().reset();
      context.read<MemberSessionProvider>().clearSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    final list = context.watch<MyAppointmentsProvider>();
    final profile = session.profile;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mis Citas',
              style: LuminaFaithDesignSystem.headlineSm.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (profile != null)
              Text(
                profile.fullName,
                style: LuminaFaithDesignSystem.bodySm.copyWith(
                  color: LuminaFaithDesignSystem.secondary,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Cambiar identificación',
            onPressed: _logout,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: LuminaFaithDesignSystem.cardBorderColor,
            height: 1,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'my_appointments_fab',
        onPressed: _openNew,
        backgroundColor: LuminaFaithDesignSystem.primaryContainer,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: _buildBody(list),
    );
  }

  Widget _buildBody(MyAppointmentsProvider list) {
    if (list.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (list.error != null && list.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.secondary.withValues(
                    alpha: 0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_off_outlined,
                  size: 32,
                  color: LuminaFaithDesignSystem.secondary,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                list.error!,
                textAlign: TextAlign.center,
                style: LuminaFaithDesignSystem.bodyMd,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              OutlinedButton(
                onPressed: _refresh,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.primaryContainer.withValues(
                    alpha: 0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_today_outlined,
                  size: 40,
                  color: LuminaFaithDesignSystem.primary,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                'Aún no tienes citas',
                style: LuminaFaithDesignSystem.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              Text(
                'Solicita tu primera cita usando el botón +',
                style: LuminaFaithDesignSystem.bodyMd.copyWith(
                  color: LuminaFaithDesignSystem.secondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              ElevatedButton.icon(
                onPressed: _openNew,
                icon: const Icon(Icons.add),
                label: const Text('Solicitar mi primera cita'),
              ),
            ],
          ),
        ),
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
          final a = list.items[i];
          return AppointmentCard(
            appointment: a,
            onTap: () => _openDetail(a.id),
          );
        },
      ),
    );
  }
}
