import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/utils/extensions/app_context.dart';
import '../../domain/entities/settings_section.dart';
import 'settings_palette.dart';

class SettingsListTile extends StatelessWidget {
  const SettingsListTile({
    required this.section,
    required this.onTap,
    super.key,
  });

  final SettingsSection section;
  final VoidCallback onTap;

  static List<List<dynamic>> iconFor(String id) {
    return switch (id) {
      'my_personal_information' => HugeIcons.strokeRoundedUserAccount,
      'my_locations' => HugeIcons.strokeRoundedLocation01,
      'payment_information' => HugeIcons.strokeRoundedCreditCard,
      'my_personal_files' => HugeIcons.strokeRoundedFolder01,
      'my_badges' => HugeIcons.strokeRoundedAward02,
      'account_type' => HugeIcons.strokeRoundedCrown,
      'change_password' => HugeIcons.strokeRoundedLockPassword,
      'appearance' => HugeIcons.strokeRoundedPaintBoard,
      'notification_management' => HugeIcons.strokeRoundedNotification03,
      'security_manage' => HugeIcons.strokeRoundedShield01,
      'languages' => HugeIcons.strokeRoundedLanguageSkill,
      'my_books' => HugeIcons.strokeRoundedBooks02,
      'downloads' => HugeIcons.strokeRoundedDownload04,
      'ai_text_tools' => HugeIcons.strokeRoundedSparkles,
      'wishlist' => HugeIcons.strokeRoundedFavourite,
      'collections' => HugeIcons.strokeRoundedBookmark01,
      'recent_badges' => HugeIcons.strokeRoundedMedal01,
      'achievement_levels' => HugeIcons.strokeRoundedChartIncrease,
      'my_orders' => HugeIcons.strokeRoundedShoppingBag02,
      'my_sells' => HugeIcons.strokeRoundedSaleTag02,
      'my_listings' => HugeIcons.strokeRoundedStore01,
      'reading_time' => HugeIcons.strokeRoundedTime04,
      'last_opened_books' => HugeIcons.strokeRoundedBookOpen01,
      _ => HugeIcons.strokeRoundedSettings02,
    };
  }

  @override
  Widget build(BuildContext context) {
    final SettingsPalette palette = SettingsPalette.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: palette.accent.withValues(
                  alpha: palette.isDark ? 0.16 : 0.1,
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: HugeIcon(
                  icon: iconFor(section.id),
                  color: palette.active,
                  size: 19,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                section.labelKey.tr(),
                style: TextStyle(
                  fontSize: 15,
                  color: palette.text,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            HugeIcon(
              icon: context.isRTL
                  ? HugeIcons.strokeRoundedArrowLeft01
                  : HugeIcons.strokeRoundedArrowRight01,
              color: palette.inactiveIcon,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
