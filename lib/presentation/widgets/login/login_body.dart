import 'package:material_ui/material_ui.dart';
import '../../providers/auth_provider.dart';
import '../../screens/login_screen.dart';
import 'login_actions.dart';
import 'login_admin_card.dart';
import 'login_controllers.dart';
import 'login_header.dart';
import 'login_member_card.dart';
import 'login_mode_toggle.dart';
import 'login_two_factor_card.dart';

class LoginBody extends StatelessWidget {
  final AuthProvider auth;
  final LoginFormControllers ctrl;
  final AuthMode mode;
  final bool obscurePassword;
  final bool memberLoading;
  final String? memberError;
  final ValueChanged<AuthMode> onModeChanged;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmitMember;

  const LoginBody({
    super.key,
    required this.auth,
    required this.ctrl,
    required this.mode,
    required this.obscurePassword,
    required this.memberLoading,
    required this.memberError,
    required this.onModeChanged,
    required this.onToggleObscure,
    required this.onSubmitMember,
  });

  @override
  Widget build(BuildContext context) {
    final isAdminLoading = auth.status == AuthStatus.authenticating;
    return Column(
      children: [
        LoginHeader(is2FaRequired: auth.isTwoFactorRequired),
        const SizedBox(height: 20),
        if (auth.isTwoFactorRequired)
          LoginTwoFactorCard(
            formKey: ctrl.totpFormKey,
            totpController: ctrl.totp,
            auth: auth,
            isLoading: isAdminLoading,
            onSubmit: () => submitTwoFactorLogin(
              context,
              formKey: ctrl.totpFormKey,
              totpCtrl: ctrl.totp,
            ),
            onCancel: () {
              ctrl.totp.clear();
              auth.cancel2Fa();
            },
          )
        else ...[
          LoginModeToggle(mode: mode, onChanged: onModeChanged),
          const SizedBox(height: 20),
          if (mode == AuthMode.member)
            LoginMemberCard(
              formKey: ctrl.memberFormKey,
              docController: ctrl.doc,
              loading: memberLoading,
              error: memberError,
              onSubmit: onSubmitMember,
            )
          else
            LoginAdminCard(
              formKey: ctrl.adminFormKey,
              emailController: ctrl.email,
              passwordController: ctrl.password,
              obscurePassword: obscurePassword,
              onToggleObscure: onToggleObscure,
              auth: auth,
              isLoading: isAdminLoading,
              onSubmit: () => submitAdminLogin(
                context,
                formKey: ctrl.adminFormKey,
                email: ctrl.email.text,
                password: ctrl.password.text,
              ),
            ),
        ],
      ],
    );
  }
}
