import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/shared.dart';
import '../../data/data_sources/audiobook_progress_store.dart';
import '../../data/data_sources/library_tabs_remote_data_source.dart';
import '../../domain/entities/library_book_entity.dart';
import '../logic/library_tabs_cubit.dart';
import '../models/library_details_navigation_data.dart';
import '../screen/audiobook_player_screen.dart';
import 'library_book_card.dart';

/// Text for the library tabs: `library_details.tab_content.<key>`.
String libraryTabText(String key, {List<String>? args}) =>
    'library_details.tab_content.$key'.tr(args: args);

/// The tab bar under the library logo. The selected tab shows its label.
class LibraryTabBar extends StatelessWidget {
  const LibraryTabBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final LibraryTab selected;
  final ValueChanged<LibraryTab> onSelect;

  static const Map<LibraryTab, List<List<dynamic>>> _icons =
      <LibraryTab, List<List<dynamic>>>{
        LibraryTab.general: HugeIcons.strokeRoundedStore04,
        LibraryTab.profile: HugeIcons.strokeRoundedLocationUser01,
        LibraryTab.branches: HugeIcons.strokeRoundedBuilding03,
        LibraryTab.books: HugeIcons.strokeRoundedBooks01,
        LibraryTab.audio: HugeIcons.strokeRoundedHeadphones,
      };

  @override
  Widget build(BuildContext context) {
    final Color active = context.isDark
        ? AppColors.primary300
        : AppColors.forestGreen;
    final Color inactive = context.isDark
        ? AppColors.textTertiaryDark
        : AppColors.primary700;

    return Container(
      height: 62,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: context.isDark
                ? AppColors.outlineDark
                : AppColors.primary100,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
      child: Row(
        children: LibraryTab.values
            .map((LibraryTab tab) {
              final bool isSelected = tab == selected;
              final String label = 'library_details.tabs.${tab.name}'.tr();
              final Widget content = AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                height: 61,
                padding: EdgeInsets.symmetric(
                  horizontal: isSelected
                      ? AppSpacing.spacing8
                      : AppSpacing.spacing4,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (context.isDark
                            ? AppColors.settingsCardBackgroundDark
                            : AppColors.primary50)
                      : Colors.transparent,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.radius12),
                  ),
                  border: isSelected
                      ? Border(bottom: BorderSide(color: active, width: 3))
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    HugeIcon(
                      icon: _icons[tab]!,
                      color: isSelected ? active : inactive,
                      size: 25,
                    ),
                    if (isSelected) ...<Widget>[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: active,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
              return Expanded(
                flex: isSelected ? 5 : 2,
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: label,
                  child: InkWell(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.radius12),
                    ),
                    onTap: () => onSelect(tab),
                    child: content,
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

/* ------------------------------------------------------------- shared bits */

Color _accent(BuildContext context) =>
    context.isDark ? AppColors.primary300 : AppColors.forestGreen;

Color _heading(BuildContext context) =>
    context.isDark ? AppColors.primary300 : AppColors.libraryGreen;

BoxDecoration _cardDecoration(BuildContext context) => BoxDecoration(
  color: context.isDark
      ? AppColors.settingsCardBackgroundDark
      : AppColors.primary50,
  borderRadius: BorderRadius.circular(AppRadius.radius16),
  border: Border.all(
    color: context.isDark ? AppColors.outlineDark : AppColors.primary100,
  ),
);

Future<void> _open(BuildContext context, Uri uri) async {
  bool opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(libraryTabText('open_failed'))));
  }
}

String _digits(String phone) => phone.replaceAll(RegExp(r'[^0-9+]'), '');

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacing12),
      child: Text(
        text,
        style: AppTextStyles.titleMedium.copyWith(
          color: _heading(context),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.spacing40),
      child: Center(child: CircularProgressIndicator(color: _accent(context))),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final List<List<dynamic>> icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing32,
        vertical: AppSpacing.spacing40,
      ),
      child: Column(
        children: <Widget>[
          HugeIcon(icon: icon, color: AppColors.primary400, size: 48),
          const SizedBox(height: AppSpacing.spacing16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: context.appTextSecondary,
            ),
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: AppSpacing.spacing16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(libraryTabText('retry')),
              style: OutlinedButton.styleFrom(
                foregroundColor: _accent(context),
                side: BorderSide(color: _accent(context)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Loading, error and empty states shared by every tab.
Widget _sectionView<T>({
  required BuildContext context,
  required Section<T> section,
  required VoidCallback onRetry,
  required bool Function(T data) isEmpty,
  required String emptyText,
  required List<List<dynamic>> emptyIcon,
  required Widget Function(T data) builder,
}) {
  if (section.loading || section.isIdle) return const _Loading();
  if (section.error != null || section.data == null) {
    return _Message(
      icon: HugeIcons.strokeRoundedWifiError01,
      text: libraryTabText('load_failed'),
      onRetry: onRetry,
    );
  }
  final T data = section.data as T;
  if (isEmpty(data)) return _Message(icon: emptyIcon, text: emptyText);
  return builder(data);
}

/* ---------------------------------------------------------------- profile */

class LibraryProfileTab extends StatelessWidget {
  const LibraryProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final LibraryTabsCubit cubit = context.read<LibraryTabsCubit>();
    final LibraryTabsState state = context.watch<LibraryTabsCubit>().state;
    return _sectionView<LibraryProfile>(
      context: context,
      section: state.profile,
      onRetry: () => cubit.select(LibraryTab.profile),
      isEmpty: (_) => false,
      emptyText: '',
      emptyIcon: HugeIcons.strokeRoundedStore04,
      builder: (LibraryProfile p) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.spacing20,
          AppSpacing.spacing24,
          AppSpacing.spacing20,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _AboutCard(profile: p),
            const SizedBox(height: AppSpacing.spacing24),
            _SectionHeading(libraryTabText('at_a_glance')),
            _StatsGrid(profile: p),
            const SizedBox(height: AppSpacing.spacing24),
            _SectionHeading(libraryTabText('contact')),
            _ContactRow(profile: p),
            if (p.openingHours.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.spacing24),
              _SectionHeading(libraryTabText('opening_hours')),
              _HoursCard(hours: p.openingHours),
            ],
            if (p.categories.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.spacing24),
              _SectionHeading(libraryTabText('categories')),
              Wrap(
                spacing: AppSpacing.spacing8,
                runSpacing: AppSpacing.spacing8,
                children: p.categories
                    .map((LibraryCategoryCount c) {
                      final String name = context.isRTL && c.nameAr.isNotEmpty
                          ? c.nameAr
                          : c.nameEn;
                      return Chip(
                        label: Text('$name · ${c.booksCount}'),
                        backgroundColor: context.isDark
                            ? AppColors.outlineDark
                            : AppColors.primary100,
                        side: BorderSide.none,
                        labelStyle: AppTextStyles.bodySmall.copyWith(
                          color: _heading(context),
                        ),
                      );
                    })
                    .toList(growable: false),
              ),
            ],
            const SizedBox(height: AppSpacing.spacing24),
            _SectionHeading(libraryTabText('authors_title')),
            const _AuthorsList(),
          ],
        ),
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.profile});

  final LibraryProfile profile;

  @override
  Widget build(BuildContext context) {
    final List<String> facts = <String>[
      if (profile.location.isNotEmpty) profile.location,
      if (profile.foundedYear != null)
        libraryTabText('founded', args: <String>['${profile.foundedYear}']),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spacing18),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            libraryTabText('about'),
            style: AppTextStyles.titleMedium.copyWith(
              color: _heading(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          if (profile.description.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.spacing8),
            Text(
              profile.description,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.appTextSecondary,
                height: 1.5,
              ),
            ),
          ],
          if (facts.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.spacing12),
            Wrap(
              spacing: AppSpacing.spacing16,
              runSpacing: AppSpacing.spacing8,
              children: <Widget>[
                for (final String fact in facts)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        fact == profile.location
                            ? Icons.place_outlined
                            : Icons.history_edu_outlined,
                        size: 18,
                        color: _accent(context),
                      ),
                      const SizedBox(width: AppSpacing.spacing4),
                      Text(
                        fact,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: context.appTextPrimary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.profile});

  final LibraryProfile profile;

  @override
  Widget build(BuildContext context) {
    final List<(int, String)> stats = <(int, String)>[
      (profile.books, libraryTabText('stat_books')),
      (profile.digitalBooks, libraryTabText('stat_digital')),
      (profile.printedBooks, libraryTabText('stat_printed')),
      (profile.audiobooks, libraryTabText('stat_audio')),
      (profile.authors, libraryTabText('stat_authors')),
      (profile.branches, libraryTabText('stat_branches')),
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.spacing10,
      crossAxisSpacing: AppSpacing.spacing10,
      childAspectRatio: 1.25,
      children: stats
          .map(((int, String) s) {
            return Container(
              decoration: _cardDecoration(context),
              padding: const EdgeInsets.all(AppSpacing.spacing8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    '${s.$1}',
                    style: AppTextStyles.h3.copyWith(
                      color: _accent(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    s.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: context.appTextSecondary,
                    ),
                  ),
                ],
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.profile});

  final LibraryProfile profile;

  @override
  Widget build(BuildContext context) {
    final List<Widget> buttons = <Widget>[
      if (profile.phone.isNotEmpty)
        _ContactButton(
          icon: Icons.call_outlined,
          label: libraryTabText('call'),
          onTap: () =>
              _open(context, Uri(scheme: 'tel', path: _digits(profile.phone))),
        ),
      if (profile.whatsapp.isNotEmpty)
        _ContactButton(
          icon: Icons.chat_outlined,
          label: libraryTabText('whatsapp'),
          onTap: () => _open(
            context,
            Uri.parse(
              'https://wa.me/${_digits(profile.whatsapp).replaceAll('+', '')}',
            ),
          ),
        ),
      if (profile.email.isNotEmpty)
        _ContactButton(
          icon: Icons.mail_outline_rounded,
          label: libraryTabText('email'),
          onTap: () =>
              _open(context, Uri(scheme: 'mailto', path: profile.email)),
        ),
    ];
    return Row(
      children: <Widget>[
        for (int i = 0; i < buttons.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.spacing10),
          Expanded(child: buttons[i]),
        ],
      ],
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        backgroundColor: context.isDark
            ? AppColors.outlineDark
            : AppColors.primary100,
        foregroundColor: _heading(context),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius12),
        ),
      ),
    );
  }
}

class _HoursCard extends StatelessWidget {
  const _HoursCard({required this.hours});

  final List<OpeningHours> hours;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(context),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing18,
        vertical: AppSpacing.spacing8,
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < hours.length; i++) ...<Widget>[
            if (i > 0)
              Divider(
                height: 1,
                color: context.isDark
                    ? AppColors.outlineDark
                    : AppColors.primary100,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.spacing10,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.schedule_rounded,
                    size: 18,
                    color: _accent(context),
                  ),
                  const SizedBox(width: AppSpacing.spacing10),
                  Expanded(
                    child: Text(
                      context.isRTL && hours[i].daysAr.isNotEmpty
                          ? hours[i].daysAr
                          : hours[i].days,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: context.appTextPrimary,
                      ),
                    ),
                  ),
                  Text(
                    hours[i].hours,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: _heading(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AuthorsList extends StatelessWidget {
  const _AuthorsList();

  @override
  Widget build(BuildContext context) {
    final LibraryTabsCubit cubit = context.read<LibraryTabsCubit>();
    final Section<List<LibraryAuthor>> section = context
        .watch<LibraryTabsCubit>()
        .state
        .authors;
    return _sectionView<List<LibraryAuthor>>(
      context: context,
      section: section,
      onRetry: cubit.loadAuthors,
      isEmpty: (List<LibraryAuthor> a) => a.isEmpty,
      emptyText: libraryTabText('books_empty'),
      emptyIcon: HugeIcons.strokeRoundedUserGroup,
      builder: (List<LibraryAuthor> authors) => Column(
        children: authors
            .map((LibraryAuthor a) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.spacing10),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.radius16),
                    onTap: () =>
                        context.pushTo(AppRoutes.authorDetailsPath(a.id)),
                    child: Ink(
                      decoration: _cardDecoration(context),
                      padding: const EdgeInsets.all(AppSpacing.spacing12),
                      child: Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: context.isDark
                                ? AppColors.outlineDark
                                : AppColors.primary200,
                            child: Text(
                              a.name.isEmpty ? '?' : a.name.characters.first,
                              style: AppTextStyles.titleMedium.copyWith(
                                color: _heading(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.spacing12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  a.name,
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: context.appTextPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (a.bio.isNotEmpty)
                                  Text(
                                    a.bio,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: context.appTextSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.spacing8),
                          Text(
                            'library_details.tab_content.books_count'.plural(
                              a.booksCount,
                            ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: _accent(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            context.isRTL
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            color: _accent(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

/* --------------------------------------------------------------- branches */

class LibraryBranchesTab extends StatelessWidget {
  const LibraryBranchesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final LibraryTabsCubit cubit = context.read<LibraryTabsCubit>();
    final Section<List<LibraryBranch>> section = context
        .watch<LibraryTabsCubit>()
        .state
        .branches;
    return _sectionView<List<LibraryBranch>>(
      context: context,
      section: section,
      onRetry: cubit.loadBranches,
      isEmpty: (List<LibraryBranch> b) => b.isEmpty,
      emptyText: libraryTabText('branches_empty'),
      emptyIcon: HugeIcons.strokeRoundedBuilding03,
      builder: (List<LibraryBranch> branches) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.spacing20,
          AppSpacing.spacing24,
          AppSpacing.spacing20,
          0,
        ),
        child: Column(
          children: <Widget>[
            for (int i = 0; i < branches.length; i++)
              AppEntrance(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.spacing14),
                  child: _BranchCard(branch: branches[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BranchCard extends StatelessWidget {
  const _BranchCard({required this.branch});

  final LibraryBranch branch;

  @override
  Widget build(BuildContext context) {
    final String name = context.isRTL && branch.nameAr.isNotEmpty
        ? branch.nameAr
        : branch.name;
    Widget line(IconData icon, String text, {TextDirection? direction}) =>
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.spacing8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, size: 18, color: _accent(context)),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: Text(
                  text,
                  textDirection: direction,
                  textAlign: context.isRTL ? TextAlign.right : TextAlign.left,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: context.appTextSecondary,
                  ),
                ),
              ),
            ],
          ),
        );

    return Container(
      decoration: _cardDecoration(context),
      padding: const EdgeInsets.all(AppSpacing.spacing18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  name,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: _heading(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (branch.isMain)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing10,
                    vertical: AppSpacing.spacing4,
                  ),
                  decoration: BoxDecoration(
                    color: _accent(context),
                    borderRadius: BorderRadius.circular(AppRadius.radius20),
                  ),
                  child: Text(
                    libraryTabText('main_branch'),
                    style: AppTextStyles.caption.copyWith(
                      color: context.isDark
                          ? AppColors.libraryGreen
                          : Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          line(Icons.place_outlined, '${branch.address}, ${branch.city}'),
          if (branch.openingHours.isNotEmpty)
            line(
              Icons.schedule_rounded,
              branch.openingHours,
              direction: TextDirection.ltr,
            ),
          if (branch.phone.isNotEmpty)
            line(
              Icons.call_outlined,
              branch.phone,
              direction: TextDirection.ltr,
            ),
          const SizedBox(height: AppSpacing.spacing14),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _open(
                    context,
                    Uri.parse(
                      'https://www.google.com/maps/search/?api=1&query='
                      '${branch.latitude},${branch.longitude}',
                    ),
                  ),
                  icon: const Icon(Icons.directions_outlined, size: 20),
                  label: Text(libraryTabText('directions')),
                  style: FilledButton.styleFrom(
                    backgroundColor: _accent(context),
                    foregroundColor: context.isDark
                        ? AppColors.libraryGreen
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.radius12),
                    ),
                  ),
                ),
              ),
              if (branch.phone.isNotEmpty) ...<Widget>[
                const SizedBox(width: AppSpacing.spacing10),
                Expanded(
                  child: _ContactButton(
                    icon: Icons.call_outlined,
                    label: libraryTabText('call'),
                    onTap: () => _open(
                      context,
                      Uri(scheme: 'tel', path: _digits(branch.phone)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ books */

class LibraryBooksTab extends StatelessWidget {
  const LibraryBooksTab({super.key});

  @override
  Widget build(BuildContext context) {
    final LibraryTabsCubit cubit = context.read<LibraryTabsCubit>();
    final LibraryTabsState state = context.watch<LibraryTabsCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.spacing20,
            AppSpacing.spacing20,
            AppSpacing.spacing20,
            AppSpacing.spacing8,
          ),
          child: Wrap(
            spacing: AppSpacing.spacing8,
            children: BookFormatFilter.values
                .map((BookFormatFilter f) {
                  final bool selected = f == state.bookFilter;
                  return ChoiceChip(
                    label: Text(libraryTabText('filter_${f.name}')),
                    selected: selected,
                    onSelected: (_) => cubit.filterBooks(f),
                    showCheckmark: false,
                    selectedColor: _accent(context),
                    backgroundColor: context.isDark
                        ? AppColors.outlineDark
                        : AppColors.primary50,
                    side: BorderSide(
                      color: selected
                          ? _accent(context)
                          : (context.isDark
                                ? AppColors.outlineDark
                                : AppColors.primary200),
                    ),
                    labelStyle: AppTextStyles.bodySmall.copyWith(
                      color: selected
                          ? (context.isDark
                                ? AppColors.libraryGreen
                                : Colors.white)
                          : _heading(context),
                      fontWeight: FontWeight.w600,
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ),
        _sectionView<List<LibraryBookEntity>>(
          context: context,
          section: state.books,
          onRetry: cubit.loadBooks,
          isEmpty: (List<LibraryBookEntity> b) => b.isEmpty,
          emptyText: libraryTabText('books_empty'),
          emptyIcon: HugeIcons.strokeRoundedBooks01,
          builder: (List<LibraryBookEntity> books) => Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing8,
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: books.length + (state.booksHasMore ? 1 : 0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisExtent: 215,
                crossAxisSpacing: AppSpacing.spacing4,
                mainAxisSpacing: AppSpacing.spacing12,
              ),
              itemBuilder: (BuildContext context, int index) {
                if (index >= books.length) return const _Loading();
                final LibraryBookEntity book = books[index];
                return Center(
                  child: LibraryDetailsBookCard(
                    book: book,
                    onTap: () => context.pushTo(
                      AppRoutes.bookDetailsPath(book.bookId, book.listingId),
                      extra: BookDetailsNavigationData(book: book),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/* ------------------------------------------------------------------ audio */

String formatDuration(int seconds) {
  final int h = seconds ~/ 3600;
  final int m = (seconds % 3600) ~/ 60;
  final int s = seconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

class LibraryAudioTab extends StatelessWidget {
  const LibraryAudioTab({super.key});

  @override
  Widget build(BuildContext context) {
    final LibraryTabsCubit cubit = context.read<LibraryTabsCubit>();
    final Section<List<Audiobook>> section = context
        .watch<LibraryTabsCubit>()
        .state
        .audiobooks;
    return _sectionView<List<Audiobook>>(
      context: context,
      section: section,
      onRetry: cubit.loadAudiobooks,
      isEmpty: (List<Audiobook> a) => a.isEmpty,
      emptyText: libraryTabText('audio_empty'),
      emptyIcon: HugeIcons.strokeRoundedHeadphones,
      builder: (List<Audiobook> books) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.spacing20,
          AppSpacing.spacing24,
          AppSpacing.spacing20,
          0,
        ),
        child: Column(
          children: <Widget>[
            for (int i = 0; i < books.length; i++)
              AppEntrance(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.spacing14),
                  child: AppPressable(child: _AudiobookCard(book: books[i])),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AudiobookCard extends StatefulWidget {
  const _AudiobookCard({required this.book});

  final Audiobook book;

  @override
  State<_AudiobookCard> createState() => _AudiobookCardState();
}

class _AudiobookCardState extends State<_AudiobookCard> {
  final AudiobookProgressStore _store = AudiobookProgressStore(
    sl<SharedPreferences>(),
  );

  Audiobook get book => widget.book;

  /// Share of the whole book already heard, 0..1, or null if not started.
  double? _heard(AudiobookProgress? p) {
    if (p == null || book.totalSeconds <= 0) return null;
    int before = 0;
    for (int i = 0; i < p.chapter && i < book.chapters.length; i++) {
      before += book.chapters[i].seconds;
    }
    return ((before + p.position.inSeconds) / book.totalSeconds).clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final AudiobookProgress? progress = _store.load(book.id);
    final double? heard = _heard(progress);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.radius16),
        onTap: () async {
          await AudiobookPlayerScreen.open(context, book);
          if (mounted) setState(() {}); // show the new resume point
        },
        child: Ink(
          decoration: _cardDecoration(context),
          padding: const EdgeInsets.all(AppSpacing.spacing12),
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.radius8),
                child: AppImage(
                  book.coverImageUrl,
                  width: 64,
                  height: 96,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: context.appTextPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      book.authorName,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: context.appTextSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                    Text(
                      '${libraryTabText('chapters', args: <String>['${book.chapters.length}'])}'
                      ' · ${formatDuration(book.totalSeconds)}',
                      style: AppTextStyles.caption.copyWith(
                        color: context.appTextSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    Text(
                      progress == null
                          ? libraryTabText('audio_free')
                          : libraryTabText(
                              'continue_at',
                              args: <String>[
                                '${progress.chapter + 1}',
                                formatDuration(progress.position.inSeconds),
                              ],
                            ),
                      style: AppTextStyles.caption.copyWith(
                        color: _accent(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (heard != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: AppSpacing.spacing6,
                        ),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: heard),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (_, double v, _) =>
                              LinearProgressIndicator(value: v, minHeight: 4),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _accent(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  progress == null
                      ? Icons.play_arrow_rounded
                      : Icons.replay_rounded,
                  color: context.isDark ? AppColors.libraryGreen : Colors.white,
                  size: 30,
                  semanticLabel: libraryTabText('listen'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
