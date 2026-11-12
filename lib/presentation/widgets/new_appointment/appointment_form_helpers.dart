import 'package:flutter/material.dart';
import '../../../design_system.dart';

class AppointmentSectionLabel extends StatelessWidget {
  final String text;
  const AppointmentSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: LuminaFaithDesignSystem.labelMd.copyWith(
          color: LuminaFaithDesignSystem.secondary,
        ),
      ),
    );
  }
}

class AppointmentFieldError extends StatelessWidget {
  final String msg;
  const AppointmentFieldError(this.msg, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 4),
      child: Text(
        msg,
        style: LuminaFaithDesignSystem.bodySm.copyWith(
          color: LuminaFaithDesignSystem.error,
        ),
      ),
    );
  }
}

class AppointmentSubmitErrorBanner extends StatelessWidget {
  final String error;
  const AppointmentSubmitErrorBanner(this.error, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: LuminaFaithDesignSystem.spaceXs),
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
                color: LuminaFaithDesignSystem.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
