import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'package:hugeicons/hugeicons.dart';

class ExplorerPermissionIcon extends StatelessWidget {
  const ExplorerPermissionIcon({super.key});

  static const Color _iconColor = AppColors.primary500;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 72,
      child: Center(
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedDoorOpen,
          color: _iconColor,
          size: 64,
        ),
      ),
    );
  }
}
