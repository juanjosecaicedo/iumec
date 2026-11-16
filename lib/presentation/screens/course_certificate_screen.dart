import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../providers/courses_provider.dart';
import '../widgets/prayer_requests/prayer_empty_error_view.dart';

class CourseCertificateScreen extends StatefulWidget {
  final int enrollmentId;
  final int memberId;
  const CourseCertificateScreen({
    super.key,
    required this.enrollmentId,
    required this.memberId,
  });

  @override
  State<CourseCertificateScreen> createState() =>
      _CourseCertificateScreenState();
}

class _CourseCertificateScreenState extends State<CourseCertificateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoursesProvider>().loadCertificate(
            enrollmentId: widget.enrollmentId,
            memberId: widget.memberId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CoursesProvider>();
    final cert = p.certificate;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Certificado'))),
      body: p.certLoading
          ? const Center(child: CircularProgressIndicator())
          : p.certError != null || cert == null
              ? PrayerEmptyOrErrorView(
                  icon: Icons.error_outline,
                  title: context.tr('No se pudo cargar'),
                  subtitle: p.certError ?? '',
                  actionLabel: 'Reintentar',
                  onAction: () => p.loadCertificate(
                    enrollmentId: widget.enrollmentId,
                    memberId: widget.memberId,
                  ),
                )
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: LuminaFaithDesignSystem.primary, width: 2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.workspace_premium, size: 48, color: LuminaFaithDesignSystem.primary),
                            const SizedBox(height: 10),
                            Text(cert.churchName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 8),
                            Text(cert.memberName,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(cert.courseName,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: LuminaFaithDesignSystem.primary)),
                            const SizedBox(height: 16),
                            QrImageView(data: cert.certificateCode, size: 140),
                            const SizedBox(height: 8),
                            Text(cert.certificateCode, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            if (cert.issuedAt != null) ...[
                              const SizedBox(height: 6),
                              Text(DateFormat.yMMMd().format(cert.issuedAt!), style: const TextStyle(fontSize: 12)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }
}
