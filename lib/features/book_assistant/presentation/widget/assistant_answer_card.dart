import 'package:flutter/material.dart';

import '../../../../core/shared.dart';
import '../../domain/entities/assistant_book.dart';
import '../../domain/entities/assistant_response.dart';

class AssistantAnswerCard extends StatelessWidget {
  const AssistantAnswerCard({
    required this.response,
    required this.scale,
    super.key,
  });

  final AssistantResponse response;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final AssistantBook? book = response.books.isEmpty
        ? null
        : response.books.first;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadiusDirectional.only(
          topEnd: Radius.circular(22 * scale),
          bottomStart: Radius.circular(22 * scale),
          bottomEnd: Radius.circular(22 * scale),
          topStart: Radius.circular(6 * scale),
        ),
        border: Border.all(color: context.appBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (book != null) ...<Widget>[
            Container(
              padding: EdgeInsets.all(12 * scale),
              decoration: BoxDecoration(
                color: context.appSubtleSurface,
                borderRadius: BorderRadius.circular(16 * scale),
              ),
              child: Row(
                children: <Widget>[
                  AppBook3D(
                    width: 64 * scale,
                    height: 92 * scale,
                    angle: -0.32,
                    coverUrl: book.coverUrl,
                    child: AppImage(
                      book.coverUrl,
                      width: 64 * scale,
                      height: 92 * scale,
                      fit: BoxFit.cover,
                      errorWidget: Container(
                        width: 72 * scale,
                        height: 96 * scale,
                        color: context.appSubtleSurface,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.menu_book_outlined,
                          color: AppColors.primary600,
                          size: 28 * scale,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16 * scale),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Thmanyah Serif Display',
                            fontWeight: FontWeight.w500,
                            color: context.isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.libraryGreen,
                            fontSize: 19 * scale,
                            height: 1.1,
                          ),
                        ),
                        if (book.author.trim().isNotEmpty) ...<Widget>[
                          SizedBox(height: 5 * scale),
                          Text(
                            book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: context.appTextSecondary,
                              fontSize: 12 * scale,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.bookmark_border,
                    color: AppColors.gold,
                    size: 20 * scale,
                  ),
                ],
              ),
            ),
            SizedBox(height: 12 * scale),
          ],
          Text(
            response.answer,
            textAlign: TextAlign.start,
            style: AppTextStyles.bodyMedium.copyWith(
              color: context.appTextPrimary,
              fontSize: 15 * scale,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}
