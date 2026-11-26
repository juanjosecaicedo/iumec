import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/login/login_actions.dart';
import '../widgets/login/login_body.dart';
import '../widgets/login/login_controllers.dart';
import '../widgets/login/login_header.dart';
import '../widgets/login/login_scroll_area.dart';
import '../widgets/login/two_factor_view.dart';

enum AuthMode { member, admin }

class LoginScreen extends StatefulWidget {
  final AuthMode initialMode;
  const LoginScreen({super.key, this.initialMode = AuthMode.member});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late AuthMode _mode;
  final _ctrl = LoginFormControllers();
  bool _obscurePassword = true;
  bool _memberLoading = false;
  String? _memberError;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submitMember() async {
    final doc = _ctrl.doc.text.trim();
    if (doc.isEmpty) {
      return setState(() => _memberError = 'Ingresa tu número de documento');
    }
    setState(() {
      _memberLoading = true;
      _memberError = null;
    });
    final error = await lookupMemberLogin(context, doc: doc);
    if (mounted) {
      setState(() {
        _memberLoading = false;
        _memberError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: buildLoginAppBar(
        context,
        auth,
        Theme.of(context).colorScheme.onSurface,
      ),
      body: auth.isTwoFactorRequired
          ? TwoFactorView(
              auth: auth,
              onSubmit: (code, {required isRecoveryCode}) =>
                  submitTwoFactorLogin(context, code, isRecoveryCode),
            )
          : LoginScrollArea(
              child: LoginBody(
                auth: auth,
                ctrl: _ctrl,
                mode: _mode,
                obscurePassword: _obscurePassword,
                memberLoading: _memberLoading,
                memberError: _memberError,
                onModeChanged: (m) => setState(() => _mode = m),
                onToggleObscure: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                onSubmitMember: _submitMember,
              ),
            ),
    );
  }
}
