import 'package:material_ui/material_ui.dart';
import '../providers/member_lookup_session.dart';
import '../widgets/document_lookup/document_lookup_body.dart';
import '../widgets/document_lookup/lookup_cooldown_mixin.dart';
import '../widgets/document_lookup/member_code_app_bar.dart';
import '../widgets/document_lookup/member_code_view.dart';

/// Generic "identify yourself by document number" screen. Reusable across
/// any feature that needs member identification (appointments, attendance,
/// ...) by taking the session, title and subtitle as parameters.
class DocumentLookupScreen extends StatefulWidget {
  final MemberLookupSession session;
  final String title;
  final String subtitle;

  /// Called once the code is accepted, for callers that pushed this screen.
  final VoidCallback? onIdentified;

  const DocumentLookupScreen({
    super.key,
    required this.session,
    required this.title,
    required this.subtitle,
    this.onIdentified,
  });

  @override
  State<DocumentLookupScreen> createState() => _DocumentLookupScreenState();
}

class _DocumentLookupScreenState extends State<DocumentLookupScreen>
    with LookupCooldownMixin {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final doc = _controller.text.trim();
    if (doc.isEmpty) return;
    await widget.session.lookup(doc);
    if (!mounted) return;
    final err = widget.session.error ?? '';
    if (err.toLowerCase().contains('demasiados')) startCooldown();
  }

  Widget _codeStep(String document, bool isLoading) {
    return MemberCodeView(
      documentNumber: document,
      isLoading: isLoading,
      error: widget.session.error,
      onSubmit: _verify,
      onResend: () => widget.session.lookup(document),
      onChangeDocument: widget.session.cancelCode,
    );
  }

  Future<void> _verify(String code) async {
    // The screen may be replaced as soon as the member is identified.
    final onIdentified = widget.onIdentified;
    final session = widget.session;
    await session.verifyCode(code);
    if (session.isIdentified) onIdentified?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final isLoading = widget.session.status == SessionStatus.loading;
        final document = widget.session.codeRequestedFor;
        // Tab shells already bring their own app bar around this screen.
        final needsBackBar = document != null &&
            !(Scaffold.maybeOf(context)?.hasAppBar ?? false);
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: needsBackBar
              ? buildMemberCodeAppBar(context, widget.session.cancelCode)
              : null,
          body: document != null
              ? _codeStep(document, isLoading)
              : DocumentLookupBody(
                  title: widget.title,
                  subtitle: widget.subtitle,
                  controller: _controller,
                  isLoading: isLoading,
                  rateLimited: rateLimited,
                  cooldownSeconds: cooldownSeconds,
                  error: widget.session.error,
                  onSubmit: _submit,
                ),
        );
      },
    );
  }
}
