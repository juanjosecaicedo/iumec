import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design_system.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );
    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLoading = auth.status == AuthStatus.authenticating;
    final isWide = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWide ? 440 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  Transform.translate(
                    offset: const Offset(0, -28),
                    child: _buildFormPanel(auth, isLoading),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 20, 64),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            LuminaFaithDesignSystem.primary,
            LuminaFaithDesignSystem.primaryContainer,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const ClipOval(
                    child: Image(
                      image: AssetImage('logo.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                Text(
                  'Bienvenido de nuevo',
                  style: LuminaFaithDesignSystem.headlineLg.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ingresa tus credenciales para continuar',
                  style: LuminaFaithDesignSystem.bodyMd.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormPanel(AuthProvider auth, bool isLoading) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(LuminaFaithDesignSystem.radiusXl),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'El correo es requerido';
                }
                if (!RegExp(
                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                ).hasMatch(v.trim())) {
                  return 'Correo inválido';
                }
                return null;
              },
              decoration: LuminaFaithDesignSystem.fieldDecoration(
                label: 'Correo electrónico',
                icon: Icons.mail_outline,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              validator: (v) => (v == null || v.isEmpty)
                  ? 'La contraseña es requerida'
                  : null,
              onFieldSubmitted: (_) => _submit(),
              decoration: LuminaFaithDesignSystem.fieldDecoration(
                label: 'Contraseña',
                icon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: LuminaFaithDesignSystem.secondary,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
            if (auth.status == AuthStatus.error) ...[
              Container(
                padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceXs),
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.errorContainer,
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusDefault,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: LuminaFaithDesignSystem.error,
                    ),
                    const SizedBox(width: LuminaFaithDesignSystem.spaceXs),
                    Expanded(
                      child: Text(
                        auth.errorMessage ?? 'Error desconocido',
                        style: LuminaFaithDesignSystem.bodySm.copyWith(
                          color: LuminaFaithDesignSystem.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            ],
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusMd,
                    ),
                  ),
                ),
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Iniciar sesión'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
