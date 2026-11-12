import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import '../../../design_system.dart';

class AttendanceInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;

  const AttendanceInfoRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
  });

  bool get _containsHtml {
    if (value == null) return false;
    return RegExp(r'<[^>]+>').hasMatch(value!);
  }

  @override
  Widget build(BuildContext context) {
    final val = value ?? '—';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                LuminaFaithDesignSystem.radiusSm,
              ),
            ),
            child: Icon(
              icon,
              size: 15,
              color: LuminaFaithDesignSystem.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: LuminaFaithDesignSystem.bodySm.copyWith(
                    color: LuminaFaithDesignSystem.secondary,
                  ),
                ),
                const SizedBox(height: 2),
                if (_containsHtml)
                  Html(
                    data: val,
                    style: {
                      "body": Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        fontSize: FontSize(14.0),
                        color: LuminaFaithDesignSystem.onBackground,
                        fontFamily: 'Inter',
                      ),
                      "p": Style(margin: Margins.only(bottom: 4)),
                    },
                  )
                else
                  Text(
                    val,
                    style: LuminaFaithDesignSystem.bodyMd.copyWith(
                      color: LuminaFaithDesignSystem.onBackground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
