import 'package:flutter/material.dart';
import '../../../design_system.dart';

class MemberListEmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onAction;

  const MemberListEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.primaryContainer.withValues(
                  alpha: 0.1,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: LuminaFaithDesignSystem.primary,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            Text(
              title,
              style: LuminaFaithDesignSystem.headlineSm.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            Text(
              subtitle,
              style: LuminaFaithDesignSystem.bodyMd.copyWith(
                color: LuminaFaithDesignSystem.secondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add),
              label: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
