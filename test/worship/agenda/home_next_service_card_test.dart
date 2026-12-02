import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/worship_assignment.dart';
import 'package:iumec/domain/usecases/get_next_worship_service_usecase.dart';
import 'package:iumec/presentation/providers/worship_next_service_provider.dart';
import 'package:iumec/presentation/widgets/home/home_next_service_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fake_agenda_repository.dart';

Future<WorshipAssignment?> pump(
  WidgetTester tester,
  FakeAgendaRepository repo,
) async {
  final p = WorshipNextServiceProvider(GetNextWorshipServiceUseCase(repo));
  await p.load();
  WorshipAssignment? opened;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ChangeNotifierProvider.value(
          value: p,
          child: HomeNextServiceCard(onOpen: (a) => opened = a),
        ),
      ),
    ),
  );
  if (find.text('View and confirm').evaluate().isNotEmpty) {
    await tester.tap(find.text('View and confirm'));
  }
  return opened;
}

void main() {
  testWidgets('shows the nearest pending service and opens it', (t) async {
    final repo = FakeAgendaRepository()
      ..upcoming = [
        assignment(5, title: 'Lejano'),
        assignment(2, title: 'Cercano'),
        assignment(
          1,
          status: WorshipAssignmentStatus.declined,
          title: 'Rechazado',
        ),
      ];
    final opened = await pump(t, repo);
    expect(find.text('Cercano'), findsOneWidget);
    expect(find.text('Rechazado'), findsNothing);
    expect(find.text('To confirm'), findsOneWidget);
    expect(opened?.id, 2);
  });

  testWidgets('accepted shows Confirmado and Ver programación', (t) async {
    final repo = FakeAgendaRepository()
      ..upcoming = [assignment(1, status: WorshipAssignmentStatus.accepted)];
    await pump(t, repo);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('View schedule'), findsOneWidget);
  });

  testWidgets('shows nothing on error or when there is no service', (t) async {
    final repo = FakeAgendaRepository()..failWith = Exception('x');
    await pump(t, repo);
    expect(find.text('Your next service'), findsNothing);
    repo
      ..failWith = null
      ..upcoming = [];
    await pump(t, repo);
    expect(find.text('Your next service'), findsNothing);
  });
}
