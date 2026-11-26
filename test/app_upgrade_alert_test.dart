import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/l10n/app_localization_delegates.dart';
import 'package:iumec/core/services/in_app_update_service.dart';
import 'package:iumec/presentation/widgets/app_upgrade_alert.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgrader/upgrader.dart';

class _PlayStoreTookOver extends InAppUpdateService {
  @override
  bool get handledByPlayStore => true;
}

class _Upgrader extends Upgrader {
  _Upgrader({required this.required});

  final bool required;

  @override
  bool blocked() => required;

  @override
  bool shouldDisplayUpgrade() => false;

  @override
  Future<bool> initialize() async => true;
}

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerSingleton<InAppUpdateService>(_PlayStoreTookOver());
  });

  tearDown(sl.reset);

  Future<void> askForDialog(WidgetTester tester, {required bool required}) async {
    await tester.pumpWidget(MaterialApp(
      // The same ones the app registers.
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: const [Locale('es'), Locale('en')],
      locale: const Locale('es'),
      home: AppUpgradeAlert(
        upgrader: _Upgrader(required: required),
        child: const SizedBox(),
      ),
    ));
    tester.state<UpgradeAlertState>(find.byType(AppUpgradeAlert)).showTheDialog(
          key: const Key('dialog'),
          context: tester.element(find.byType(SizedBox)),
          title: 'Actualiza',
          message: 'Nueva versión',
          releaseNotes: null,
          barrierDismissible: false,
          messages: UpgraderMessages(),
        );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a required update is shown even if Play offered its own flow',
      (tester) async {
    await askForDialog(tester, required: true);

    expect(find.byKey(const Key('upgrader.dialog.title')), findsOneWidget);
  });

  testWidgets('an optional update is left to Play', (tester) async {
    await askForDialog(tester, required: false);

    expect(find.byKey(const Key('upgrader.dialog.title')), findsNothing);
  });
}
