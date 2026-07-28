import 'dart:async';
import 'package:flutter/material.dart';
import '../../design_system.dart';
import '../providers/member_lookup_session.dart';
import '../widgets/gradient_header.dart';

/// Generic "identify yourself by document number" screen. Reusable across
/// any feature that needs member identification (appointments, attendance,
/// ...) by taking the session, title and subtitle as parameters instead of
/// depending on a specific provider.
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
      if (!mounted) {
        t.cancel();
        return;
      }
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
    if (err.toLowerCase().contains('demasiados')) {
      _startCooldown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);

    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final isLoading = widget.session.status == SessionStatus.loading;
        final error = widget.session.status == SessionStatus.error
            ? widget.session.error
            : null;

        return Scaffold(
          backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GradientHeader(title: widget.title, subtitle: widget.subtitle),
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: margin),
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(
                          LuminaFaithDesignSystem.getCardPadding(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _controller,
                              keyboardType: TextInputType.number,
                              enabled: !isLoading && !_rateLimited,
                              decoration:
                                  LuminaFaithDesignSystem.fieldDecoration(
                                    label: 'Número de documento',
                                    hint: 'Ej: 12345678',
                                    icon: Icons.badge_outlined,
                                  ),
                              onSubmitted: (_) => _submit(),
                            ),
                            if (error != null) ...[
                              const SizedBox(
                                height: LuminaFaithDesignSystem.spaceXs,
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    size: 16,
                                    color: LuminaFaithDesignSystem.error,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      error,
                                      style: LuminaFaithDesignSystem.bodySm
                                          .copyWith(
                                            color:
                                                LuminaFaithDesignSystem.error,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(
                              height: LuminaFaithDesignSystem.spaceMd,
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: (isLoading || _rateLimited)
                                    ? null
                                    : _submit,
                                child: isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        _rateLimited
                                            ? 'Espera $_cooldownSeconds s...'
                                            : 'Continuar',
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
