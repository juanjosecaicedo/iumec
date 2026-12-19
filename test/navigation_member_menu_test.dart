import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:iumec/domain/entities/member_profile.dart';
import 'package:iumec/presentation/widgets/navigation_member_menu.dart';
import 'package:iumec/presentation/widgets/navigation_tab_indices.dart';

void main() {
  testWidgets('NavigationMemberMenu renders Option B without church and navigates to profile', (tester) async {
    int? navigatedTab;
    const member = MemberProfile(
      id: 1,
      firstName: 'Juan José',
      lastName: 'Caicedo',
      fullName: 'Juan José Caicedo',
      documentType: 'national_id',
      documentNumber: '1112495038',
      churchName: 'IUMEC Guachené Luz y Verdad',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        home: NavigationShellScope(
          onNavigateToTab: (idx) => navigatedTab = idx,
          child: const Scaffold(
            body: Center(
              child: NavigationMemberMenu(member: member, initials: 'JJ'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('JJ'), findsOneWidget);
    expect(find.text('Juan José'), findsOneWidget);

    await tester.tap(find.text('Juan José'));
    await tester.pumpAndSettle();

    expect(find.text('Juan José Caicedo'), findsOneWidget);
    expect(find.textContaining('national_id'), findsNothing);
    expect(find.textContaining('1112495038'), findsOneWidget);
    expect(find.textContaining('IUMEC Guachené'), findsNothing);

    final profileFinder = find.byWidgetPredicate(
      (w) => w is Text && (w.data == 'Mi Perfil' || w.data == 'My Profile'),
    );
    final signOutFinder = find.byWidgetPredicate(
      (w) => w is Text && (w.data == 'Cambiar documento' || w.data == 'Change document'),
    );
    expect(profileFinder, findsOneWidget);
    expect(signOutFinder, findsOneWidget);

    await tester.tap(profileFinder);
    await tester.pumpAndSettle();

    expect(navigatedTab, NavigationTabIndex.profile);
  });
}
