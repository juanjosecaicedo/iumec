import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/appointment_session_provider.dart';
import '../widgets/gradient_header.dart';

class DocumentLookupScreen extends StatefulWidget {
  const DocumentLookupScreen({super.key});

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

    final provider = context.read<AppointmentSessionProvider>();
    await provider.lookup(doc);

    if (!mounted) return;

    final err = provider.error ?? '';
    if (err.toLowerCase().contains('demasiados')) {
      _startCooldown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final session = context.watch<AppointmentSessionProvider>();
    final isLoading = session.status == SessionStatus.loading;
    final error = session.status == SessionStatus.error ? session.error : null;

    return Scaffold(
      backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const GradientHeader(
              title: 'Mis Citas',
              subtitle:
                  'Ingresa tu número de documento para ver o gestionar '
                  'tus citas.',
            ),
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
                          decoration: LuminaFaithDesignSystem.fieldDecoration(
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
                                        color: LuminaFaithDesignSystem.error,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: LuminaFaithDesignSystem.spaceMd),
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
  }
}
