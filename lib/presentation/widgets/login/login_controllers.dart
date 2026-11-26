import 'package:material_ui/material_ui.dart';

class LoginFormControllers {
  final adminFormKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final memberFormKey = GlobalKey<FormState>();
  final doc = TextEditingController();

  void dispose() {
    for (final c in [email, password, doc]) {
      c.dispose();
    }
  }
}
