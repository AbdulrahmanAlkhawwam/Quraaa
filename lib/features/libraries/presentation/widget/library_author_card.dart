import 'package:flutter/material.dart';

import '../../../../core/shared.dart';
import '../../../../core/widgets/author_avatar.dart';
import '../logic/library_details_state.dart';

/// An author as a round portrait with the name underneath.
class LibraryAuthorCard extends StatelessWidget {
  const LibraryAuthorCard({super.key, required this.author, this.onTap});

  final LibraryAuthorViewModel author;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    return AppPressable(
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 84,
          child: Column(
            children: <Widget>[
              AuthorAvatar(photoUrl: author.imageUrl, size: 72),
              const SizedBox(height: 8),
              Text(
                author.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: dark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
