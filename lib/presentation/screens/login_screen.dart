import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/auth_provider.dart';
import '../widgets/login/login_actions.dart';
import '../widgets/login/login_body.dart';
import '../widgets/login/login_controllers.dart';
import '../widgets/login/login_header.dart';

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
    final isWide = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: buildLoginAppBar(
        context,
        auth,
        Theme.of(context).colorScheme.onSurface,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: LuminaFaithDesignSystem.getPageMargin(context),
            vertical: 12,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWide ? 420 : double.infinity,
              ),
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
          ),
        ),
      ),
    );
  }
}
