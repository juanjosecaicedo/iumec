import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../design_system.dart';
import '../providers/member_lookup_session.dart';
import '../widgets/document_lookup/document_lookup_body.dart';

/// Generic "identify yourself by document number" screen. Reusable across
/// any feature that needs member identification (appointments, attendance,
/// ...) by taking the session, title and subtitle as parameters.
class DocumentLookupScreen extends StatefulWidget {
  final MemberLookupSession session;
  final String title;
  final String subtitle;

  const DocumentLookupScreen({
    super.key,
    required this.session,
    required this.title,
    required this.subtitle,
  });

  @override
  State<DocumentLookupScreen> createState() => _DocumentLookupScreenState();
}

class _DocumentLookupScreenState extends State<DocumentLookupScreen> {
  final _controller = TextEditingController();
  bool _rateLimited = false;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _controller.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() {
      _rateLimited = true;
      _cooldownSeconds = 60;
    });
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldownSeconds--);
      if (_cooldownSeconds <= 0) {
        t.cancel();
        setState(() => _rateLimited = false);
      }
    });
  }

  Future<void> _submit() async {
    final doc = _controller.text.trim();
    if (doc.isEmpty) return;
    await widget.session.lookup(doc);
    if (!mounted) return;
    final err = widget.session.error ?? '';
    if (err.toLowerCase().contains('demasiados')) _startCooldown();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final isLoading = widget.session.status == SessionStatus.loading;
        final error = widget.session.status == SessionStatus.error
            ? widget.session.error
            : null;
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: DocumentLookupBody(
            title: widget.title,
            subtitle: widget.subtitle,
            controller: _controller,
            isLoading: isLoading,
            rateLimited: _rateLimited,
            cooldownSeconds: _cooldownSeconds,
            error: error,
            onSubmit: _submit,
          ),
        );
      },
    );
  }
}
