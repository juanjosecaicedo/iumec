import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/di/injection.dart';
import 'design_system.dart';
import 'presentation/widgets/navigation_shell.dart';

void main() {
  setupDependencies();
  runApp(const IumecApp());
}

class IumecApp extends StatelessWidget {
  const IumecApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IUMEC',
      theme: LuminaFaithDesignSystem.themeData,
      home: const NavigationShell(),
      supportedLocales: const [Locale("es", "CO")],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      locale: const Locale("es", "CO"),
    );
  }
}
