import 'dart:async';
import 'package:flutter/material.dart';
import '../../design_system.dart';
import '../providers/member_lookup_session.dart';
import 'login_screen.dart';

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
    final isWide = MediaQuery.of(context).size.width > 600;

    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final isLoading = widget.session.status == SessionStatus.loading;
        final error = widget.session.status == SessionStatus.error
            ? widget.session.error
            : null;

        return Scaffold(
          backgroundColor: LuminaFaithDesignSystem.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: margin, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWide ? 420 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Top Icon Box & Title
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF2A6C00),
                              Color(0xFF4DB806),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2A6C00).withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.badge_outlined,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.title,
                        style: LuminaFaithDesignSystem.headlineMd.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.subtitle,
                        style: LuminaFaithDesignSystem.bodySm.copyWith(
                          color: LuminaFaithDesignSystem.secondary,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: LuminaFaithDesignSystem.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: LuminaFaithDesignSystem.cardBorderColor,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Identifícate con tu Cédula',
                              style: LuminaFaithDesignSystem.labelMd.copyWith(
                                color: LuminaFaithDesignSystem.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ingresa tu número de documento para cargar tus datos personales.',
                              style: LuminaFaithDesignSystem.bodySm.copyWith(
                                color: LuminaFaithDesignSystem.secondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _controller,
                              keyboardType: TextInputType.number,
                              enabled: !isLoading && !_rateLimited,
                              decoration: LuminaFaithDesignSystem.fieldDecoration(
                                label: 'Número de documento',
                                hint: 'Ej: 1020456789',
                                icon: Icons.badge_outlined,
                              ),
                              onSubmitted: (_) => _submit(),
                            ),
                            if (error != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: LuminaFaithDesignSystem.errorContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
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
                                        style: LuminaFaithDesignSystem.bodySm.copyWith(
                                          color: LuminaFaithDesignSystem.onErrorContainer,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: LuminaFaithDesignSystem.primaryContainer,
                                  foregroundColor: const Color(0xFF082100),
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: (isLoading || _rateLimited)
                                    ? null
                                    : _submit,
                                child: isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFF082100),
                                        ),
                                      )
                                    : Text(
                                        _rateLimited
                                            ? 'Espera $_cooldownSeconds s...'
                                            : 'Continuar',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Center(
                              child: TextButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(
                                        initialMode: AuthMode.admin,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.admin_panel_settings_outlined,
                                  size: 16,
                                  color: LuminaFaithDesignSystem.secondary,
                                ),
                                label: Text(
                                  '¿Eres pastor / administrador? Iniciar sesión',
                                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                                    color: LuminaFaithDesignSystem.secondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
