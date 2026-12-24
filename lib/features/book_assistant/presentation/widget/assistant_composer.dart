import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';

class AssistantComposer extends StatelessWidget {
  const AssistantComposer({
    required this.controller,
    required this.scale,
    required this.onSubmit,
    required this.onPickBooks,
    super.key,
  });

  final TextEditingController controller;
  final double scale;
  final ValueChanged<String> onSubmit;
  final VoidCallback onPickBooks;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.isDark
        ? AppColors.primary300
        : AppColors.primary600;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        6 * scale,
        6 * scale,
        6 * scale,
        6 * scale,
      ),
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: context.appBorder),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.libraryGreen.withValues(
              alpha: context.isDark ? 0 : 0.08,
            ),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Attach a book or library.
          Tooltip(
            message: LocalizationConstants.assistantComposerAddBookKey.tr(),
            child: InkWell(
              onTap: onPickBooks,
              customBorder: const CircleBorder(),
              child: Container(
                width: 44 * scale,
                height: 44 * scale,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.appSubtleSurface,
                  shape: BoxShape.circle,
                ),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedBookPlus,
                  color: accent,
                  size: 22 * scale,
                ),
              ),
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12 * scale),
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: onSubmit,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: context.appTextPrimary,
                  fontSize: 15 * scale,
                  height: 1.35,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  hintText: 'assistant.composer.hint'.tr(),
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: context.appTextTertiary,
                    fontSize: 15 * scale,
                    height: 1.35,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          SizedBox(width: 8 * scale),
          // Send lights up once there is something to send.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (BuildContext context, TextEditingValue value, _) {
              final bool ready = value.text.trim().isNotEmpty;
              return AnimatedScale(
                scale: ready ? 1 : 0.9,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: GestureDetector(
                  onTap: ready ? () => onSubmit(controller.text) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 44 * scale,
                    height: 44 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ready
                          ? (context.isDark
                                ? AppColors.leafGreen
                                : AppColors.libraryGreen)
                          : context.appSubtleSurface,
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: context.isRTL
                            ? HugeIcons.strokeRoundedArrowLeft02
                            : HugeIcons.strokeRoundedArrowRight02,
                        color: ready
                            ? (context.isDark
                                  ? AppColors.libraryGreen
                                  : Colors.white)
                            : context.appTextTertiary,
                        size: 20 * scale,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
