import 'package:flutter/material.dart';

import '../../../../core/utils/extensions/app_context.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ExplorerPermissionButton extends StatelessWidget {
  const ExplorerPermissionButton({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    super.key,
  });

  static const double _height = 40;
  static const Color _primaryColor = AppColors.primary600;
  static const Color _outlineColor = AppColors.primary200;

  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: _height,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: isPrimary ? _primaryColor : Colors.transparent,
          foregroundColor:
              isPrimary ? AppColors.surfaceLight : context.appTextPrimary,
          side: isPrimary
              ? BorderSide.none
              : BorderSide(color: context.isDark ? context.appBorder : _outlineColor),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.explorerTitle().copyWith(
            fontSize: isPrimary ? 17 : 16,
            fontWeight: FontWeight.w400,
            height: 1,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1),
        ),
      ),
    );
  }
}
