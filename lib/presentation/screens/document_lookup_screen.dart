import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/appointment_session_provider.dart';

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
    final session = context.watch<AppointmentSessionProvider>();
    final isLoading = session.status == SessionStatus.loading;
    final error = session.status == SessionStatus.error ? session.error : null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.primaryContainer.withValues(
                    alpha: 0.15,
                  ),
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusMd,
                  ),
                ),
                child: const Icon(
                  Icons.calendar_month,
                  color: LuminaFaithDesignSystem.primary,
                  size: 28,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
              Text(
                'Mis Citas',
                style: LuminaFaithDesignSystem.headlineMd.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
              Text(
                'Ingresa tu número de documento para ver o gestionar tus citas.',
                style: LuminaFaithDesignSystem.bodyMd.copyWith(
                  color: LuminaFaithDesignSystem.secondary,
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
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
                const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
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
                        style: LuminaFaithDesignSystem.bodySm.copyWith(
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
                  onPressed: (isLoading || _rateLimited) ? null : _submit,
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
    );
  }
}
