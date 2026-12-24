import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ExplorerPermissionHeader extends StatelessWidget {
  const ExplorerPermissionHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[
            AppColors.primary800,
            AppColors.primary900,
            AppColors.libraryGreen,
          ],
        ),
      ),
      child: CustomPaint(
        child: SizedBox.expand(),
      ),
    );
  }
}

