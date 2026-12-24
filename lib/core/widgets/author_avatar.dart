import 'package:flutter/material.dart';

import '../shared.dart';
import '../theme/app_colors.dart';
import 'app_image.dart';

/// An author's round portrait. Without one (or while offline) it shows a plain
/// figure of a person, never a book cover or a letter.
class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar({super.key, required this.photoUrl, this.size = 60});

  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final Widget figure = Center(
      child: Icon(
        Icons.person_rounded,
        size: size * 0.62,
        color: dark ? AppColors.primary300 : AppColors.primary600,
      ),
    );
    final String url = photoUrl?.trim() ?? '';

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? AppColors.outlineDark : AppColors.primary50,
        ),
        child: url.isEmpty
            ? figure
            : AppImage(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorWidget: figure,
              ),
      ),
    );
  }
}
