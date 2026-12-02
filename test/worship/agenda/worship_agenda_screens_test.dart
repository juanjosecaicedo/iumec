import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/worship_assignment.dart';
import 'package:iumec/domain/entities/worship_unavailability.dart';
import 'package:iumec/domain/usecases/create_worship_unavailability_usecase.dart';
import 'package:iumec/domain/usecases/delete_worship_unavailability_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_assignments_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_unavailabilities_usecase.dart';
import 'package:iumec/domain/usecases/respond_worship_assignment_usecase.dart';
import 'package:iumec/presentation/providers/worship_agenda_provider.dart';
import 'package:iumec/presentation/providers/worship_unavailability_provider.dart';
import 'package:iumec/presentation/screens/worship/worship_unavailability_screen.dart';
import 'package:iumec/presentation/widgets/worship/agenda/worship_agenda_view.dart';
import 'package:provider/provider.dart';

import 'fake_agenda_repository.dart';

Widget host(Widget child, List<ChangeNotifier> providers) => MaterialApp(
  home: MultiProvider(
    providers: [
      for (final p in providers)
        if (p is WorshipAgendaProvider)
          ChangeNotifierProvider.value(value: p)
        else
          ChangeNotifierProvider.value(
            value: p as WorshipUnavailabilityProvider,
          ),
    ],
    child: child,
  ),
);

void main() {
  testWidgets('agenda shows the invitation and declines with a reason', (
    tester,
  ) async {
    final repo = FakeAgendaRepository()
      ..upcoming = [
        assignment(1),
        assignment(
          2,
          status: WorshipAssignmentStatus.accepted,
          title: 'Vigilia',
        ),
      ];
    final p = WorshipAgendaProvider(
      GetWorshipAssignmentsUseCase(repo),
      RespondWorshipAssignmentUseCase(repo),
    );
    await tester.pumpWidget(host(const WorshipAgendaView(), [p]));
    await tester.pumpAndSettle();
    expect(find.text('To confirm'), findsOneWidget);
    expect(find.text('Vigilia'), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Invited by Pablo Ríos'), findsOneWidget);
    expect(find.text('You lead the worship · 4 songs'), findsOneWidget);
    expect(find.byTooltip('View pending invitations'), findsOneWidget);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pablo Ríos will get a notice'), findsOneWidget);
    expect(find.textContaining('Unavailable dates'), findsWidgets);
    await tester.tap(find.text('Travel'));
    await tester.enterText(find.byType(TextField), 'Fuera');
    await tester.ensureVisible(find.text('Decline service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Decline service'));
    await tester.pumpAndSettle();
    expect(repo.responses.single, (
      1,
      WorshipAssignmentStatus.declined,
      'Travel: Fuera',
    ));
  });

  testWidgets('unavailability screen lists and removes dates', (tester) async {
    final repo = FakeAgendaRepository()
      ..unavailabilities = [
        WorshipUnavailability(
          id: 4,
          startsAt: DateTime.now().add(const Duration(days: 1)),
          endsAt: DateTime.now().add(const Duration(days: 3)),
          reason: 'Vacaciones',
        ),
      ];
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final p = WorshipUnavailabilityProvider(
      GetWorshipUnavailabilitiesUseCase(repo),
      CreateWorshipUnavailabilityUseCase(repo),
      DeleteWorshipUnavailabilityUseCase(repo),
    );
    await tester.pumpWidget(host(const WorshipUnavailabilityScreen(), [p]));
    await tester.pumpAndSettle();
    expect(find.text('Vacaciones'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove dates'));
    await tester.pumpAndSettle();
    expect(find.text('Vacaciones'), findsNothing);
    expect(find.text('You have no dates marked'), findsOneWidget);
  });
}
