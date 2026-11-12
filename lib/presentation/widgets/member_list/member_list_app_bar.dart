import 'package:flutter/material.dart';
import '../../../design_system.dart';

class MemberListAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onLogout;

  const MemberListAppBar({
    super.key,
    required this.title,
    this.subtitle,
    required this.onLogout,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: LuminaFaithDesignSystem.headlineSm.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.secondary,
              ),
            ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout_outlined),
          tooltip: 'Cambiar identificación',
          onPressed: onLogout,
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: LuminaFaithDesignSystem.cardBorderColor,
          height: 1,
        ),
      ),
    );
  }
}
