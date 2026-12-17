import 'package:flutter/material.dart';

import '../../../../core/shared.dart';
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
              Container(
                width: 72,
                height: 72,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dark ? AppColors.surfaceDark : AppColors.primary50,
                  border: Border.all(
                    color: dark ? AppColors.outlineDark : AppColors.primary100,
                    width: 2,
                  ),
                ),
                child: author.imageUrl.isNotEmpty
                    ? AppImage(
                        author.imageUrl,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorWidget: _initial(context),
                      )
                    : _initial(context),
              ),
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

  Widget _initial(BuildContext context) {
    final String name = author.name.trim();
    return Center(
      child: Text(
        name.isEmpty ? '?' : name.characters.first,
        style: TextStyle(
          fontFamily: 'Thmanyah Serif Display',
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: context.isDark ? AppColors.primary300 : AppColors.primary700,
        ),
      ),
    );
  }
}
