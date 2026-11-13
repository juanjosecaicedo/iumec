import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import '../../../core/utils/file_saver.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';
import '../../../domain/entities/public_registration_response.dart';
import 'ticket_card_widget.dart';

import '../../../core/l10n/app_strings.dart';
class RegistrationSuccessDialog extends StatefulWidget {
  final PublicEvent event;
  final PublicRegistrationResponse registration;

  const RegistrationSuccessDialog({
    super.key,
    required this.event,
    required this.registration,
  });

  static Future<void> show(
    BuildContext context,
    PublicEvent event,
    PublicRegistrationResponse registration,
  ) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) =>
          RegistrationSuccessDialog(event: event, registration: registration),
    );
  }

  @override
  State<RegistrationSuccessDialog> createState() =>
      _RegistrationSuccessDialogState();
}

class _RegistrationSuccessDialogState extends State<RegistrationSuccessDialog> {
  final GlobalKey _ticketKey = GlobalKey();
  bool _isSaving = false;

  Future<void> _saveQrToGallery() async {
    setState(() => _isSaving = true);
    try {
      final boundary =
          _ticketKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('No se pudo capturar la imagen del QR.');
      }
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        throw Exception('Error al procesar la imagen PNG.');
      }
      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final codeClean = widget.registration.registrationCode.replaceAll(
        RegExp(r'[^a-zA-Z0-9]'),
        '_',
      );
      final fileName =
          'QR_IUMEC_${codeClean.isEmpty ? widget.registration.id : codeClean}';

      await FileSaver.saveImage(pngBytes, fileName);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(context.tr('¡QR guardado en tu galería de fotos con éxito!')),
              ),
            ],
          ),
          backgroundColor: Color(0xFF2E7D32),
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo guardar la imagen: ${e.toString().replaceAll('Exception: ', '')}',
          ),
          backgroundColor: LuminaFaithDesignSystem.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success Header Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusFull,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    context.tr('¡Inscripción Exitosa!'),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Render Ticket Pass wrapped in RepaintBoundary for capture
            RepaintBoundary(
              key: _ticketKey,
              child: TicketCardWidget(
                event: widget.event,
                registration: widget.registration,
              ),
            ),
            const SizedBox(height: 16),

            // Save QR Image Action Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveQrToGallery,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: LuminaFaithDesignSystem.primary,
                        ),
                      )
                    : const Icon(Icons.download_rounded),
                label: Text(
                  _isSaving
                      ? 'Guardando en galería...'
                      : 'Guardar QR en Teléfono',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: LuminaFaithDesignSystem.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      LuminaFaithDesignSystem.radiusFull,
                    ),
                  ),
                  elevation: 4,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Close Action Button
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
                label: Text(context.tr('Cerrar')),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
