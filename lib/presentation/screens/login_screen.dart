import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../providers/auth_provider.dart';
import '../providers/member_session_provider.dart';
import 'registration_screen.dart';

enum AuthMode { member, admin }

class LoginScreen extends StatefulWidget {
  final AuthMode initialMode;
  const LoginScreen({super.key, this.initialMode = AuthMode.member});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late AuthMode _mode;

  // Admin form controllers
  final _adminFormKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  // 2FA form controllers
  final _totpFormKey = GlobalKey<FormState>();
  final _totpCtrl = TextEditingController();

  // Member form controllers
  final _memberFormKey = GlobalKey<FormState>();
  final _docCtrl = TextEditingController();
  bool _memberLoading = false;
  String? _memberError;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _totpCtrl.dispose();
    _docCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAdmin() async {
    if (!_adminFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡Bienvenido de nuevo, ${auth.user?.name ?? 'Administrador'}!',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: LuminaFaithDesignSystem.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _submit2Fa() async {
    if (!_totpFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.verify2Fa(_totpCtrl.text.trim());
    if (success && mounted) {
      _totpCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡Autenticación 2FA exitosa! Bienvenido, ${auth.user?.name ?? 'Administrador'}.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: LuminaFaithDesignSystem.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _submitMember() async {
    final doc = _docCtrl.text.trim();
    if (doc.isEmpty) {
      setState(() => _memberError = 'Ingresa tu número de documento');
      return;
    }

    setState(() {
      _memberLoading = true;
      _memberError = null;
    });

    final session = sl<MemberSessionProvider>();
    await session.lookup(doc);

    if (!mounted) return;

    setState(() => _memberLoading = false);

    if (session.isIdentified && session.profile != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡Hola, ${session.profile!.fullName}! Sesión de miembro iniciada.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: LuminaFaithDesignSystem.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } else {
      setState(() {
        _memberError =
            session.error ?? 'No se encontró un miembro con este documento.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isAdminLoading = auth.status == AuthStatus.authenticating;
    final is2FaRequired = auth.isTwoFactorRequired;
    final isWide = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      backgroundColor: LuminaFaithDesignSystem.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: LuminaFaithDesignSystem.onBackground,
          ),
          onPressed: () {
            if (is2FaRequired) {
              auth.cancel2Fa();
            } else {
              Navigator.of(context).maybePop();
            }
          },
        ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Top Icon Box & Title (matching mobile_ui_ux_design_proposal.html)
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: is2FaRequired
                            ? const [Color(0xFF0F766E), Color(0xFF14B8A6)]
                            : const [Color(0xFF2A6C00), Color(0xFF4DB806)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (is2FaRequired
                                      ? const Color(0xFF0F766E)
                                      : const Color(0xFF2A6C00))
                                  .withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        is2FaRequired
                            ? Icons.security_rounded
                            : Icons.person_outline,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    is2FaRequired ? 'Verificación 2FA' : 'Acceso & Perfil',
                    style: LuminaFaithDesignSystem.headlineMd.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    is2FaRequired
                        ? 'Protección de dos factores requerida'
                        : 'Selecciona tu modalidad según tu rol en la iglesia',
                    style: LuminaFaithDesignSystem.bodySm.copyWith(
                      color: LuminaFaithDesignSystem.secondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // If in 2FA mode, show the 2FA card. Otherwise show the segmented toggle + card
                  if (is2FaRequired) ...[
                    _buildTwoFactorCard(auth, isAdminLoading),
                  ] else ...[
                    // 2. Dual Segmented Toggle (Soy Miembro | Soy Administrador)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _mode = AuthMode.member),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _mode == AuthMode.member
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: _mode == AuthMode.member
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.06,
                                            ),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Text(
                                  'Soy Miembro',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: _mode == AuthMode.member
                                        ? LuminaFaithDesignSystem.onBackground
                                        : LuminaFaithDesignSystem.secondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _mode = AuthMode.admin),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _mode == AuthMode.admin
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: _mode == AuthMode.admin
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.06,
                                            ),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Text(
                                  'Soy Administrador',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: _mode == AuthMode.admin
                                        ? LuminaFaithDesignSystem.onBackground
                                        : LuminaFaithDesignSystem.secondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. Card Panel: Member or Admin
                    if (_mode == AuthMode.member)
                      _buildMemberCard()
                    else
                      _buildAdminCard(auth, isAdminLoading),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── MODE A: Soy Miembro (Identificación por Cédula) ───────────────────────
  Widget _buildMemberCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _memberFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.badge_outlined,
                  color: LuminaFaithDesignSystem.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Identificación por Cédula',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    color: LuminaFaithDesignSystem.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'No necesitas contraseña. Ingresa tu número de documento para consultar tus citas, asistencias y voluntariado.',
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.secondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _docCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submitMember(),
              decoration: LuminaFaithDesignSystem.fieldDecoration(
                label: 'Número de Documento',
                hint: '1020456789',
                icon: Icons.numbers_outlined,
              ),
            ),
            if (_memberError != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: LuminaFaithDesignSystem.error,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _memberError!,
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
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
                onPressed: _memberLoading ? null : _submitMember,
                child: _memberLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF082100),
                        ),
                      )
                    : const Text(
                        'Consultar mi Perfil',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '¿Aún no estás registrado? ',
                    style: LuminaFaithDesignSystem.bodySm.copyWith(
                      color: LuminaFaithDesignSystem.secondary,
                      fontSize: 12,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const RegistrationScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Regístrate aquí',
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── MODE B: Soy Administrador / Líder (Login con Contraseña) ───────────────
  Widget _buildAdminCard(AuthProvider auth, bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _adminFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: LuminaFaithDesignSystem.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ingreso Administrativo (Pastores y Staff)',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    color: LuminaFaithDesignSystem.onBackground,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Acceso para visualizar estadísticas de miembros, reportes de crecimiento y configuración.',
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.secondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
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
                label: 'Correo Electrónico',
                hint: 'pastor@iumec.org',
                icon: Icons.mail_outline,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              validator: (v) => (v == null || v.isEmpty)
                  ? 'La contraseña es requerida'
                  : null,
              onFieldSubmitted: (_) => _submitAdmin(),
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
            if (auth.status == AuthStatus.error) ...[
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
                      color: LuminaFaithDesignSystem.error,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        auth.errorMessage ?? 'Error de autenticación',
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
                  backgroundColor: LuminaFaithDesignSystem.primary,
                  foregroundColor: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: isLoading ? null : _submitAdmin,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Iniciar Sesión como Administrador',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── MODE C: Desafío 2FA (Two-Factor Authentication) ──────────────────────
  Widget _buildTwoFactorCard(AuthProvider auth, bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _totpFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  color: Color(0xFF0F766E),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Código de Seguridad (2FA)',
                  style: LuminaFaithDesignSystem.labelMd.copyWith(
                    color: LuminaFaithDesignSystem.onBackground,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Ingresa el código temporal de 6 dígitos generado por tu aplicación autenticadora (Google Authenticator, Microsoft Authenticator o Authy).',
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.secondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _totpCtrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                fontSize: 24,
                letterSpacing: 10,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
              validator: (v) {
                if (v == null || v.trim().length != 6) {
                  return 'Ingresa los 6 dígitos';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit2Fa(),
              decoration: InputDecoration(
                counterText: '',
                hintText: '000000',
                hintStyle: TextStyle(
                  fontSize: 22,
                  letterSpacing: 8,
                  color: Colors.grey.shade400,
                  fontFamily: 'monospace',
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFF0F766E),
                    width: 2,
                  ),
                ),
              ),
            ),
            if (auth.errorMessage != null) ...[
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
                      color: LuminaFaithDesignSystem.error,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        auth.errorMessage!,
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
                  backgroundColor: LuminaFaithDesignSystem.primary,
                  foregroundColor: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: isLoading ? null : _submit2Fa,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Verificar Código 2FA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  _totpCtrl.clear();
                  auth.cancel2Fa();
                },
                icon: const Icon(
                  Icons.arrow_back,
                  size: 14,
                  color: LuminaFaithDesignSystem.secondary,
                ),
                label: Text(
                  'Cancelar y volver al login',
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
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
