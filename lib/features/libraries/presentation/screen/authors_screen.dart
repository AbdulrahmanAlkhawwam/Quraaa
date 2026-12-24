import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/architecture/result.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../../home/presentation/widget/home_app_bar.dart';
import '../../domain/entities/author_entity.dart';
import '../../domain/repositories/authors_repository.dart';

/// The Authors tab: every writer in the catalogue as a card with a round
/// initial, their name and how many books they have. Tapping one opens the
/// author's page.
class AuthorsScreen extends StatefulWidget {
  const AuthorsScreen({super.key});

  @override
  State<AuthorsScreen> createState() => _AuthorsScreenState();
}

class _AuthorsScreenState extends State<AuthorsScreen> {
  final TextEditingController _search = TextEditingController();
  List<AuthorSearchResult>? _authors;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    final Result<AuthorSearchPage> result = await sl<AuthorsRepository>()
        .searchAuthors('', pageSize: 200);
    if (!mounted) return;
    result.fold(
      (ResultFailure<AuthorSearchPage> failure) =>
          setState(() => _error = failure.message),
      (AuthorSearchPage page) => setState(() {
        _authors = <AuthorSearchResult>[...page.items]
          ..sort(
            (AuthorSearchResult a, AuthorSearchResult b) =>
                b.totalBooksCount.compareTo(a.totalBooksCount),
          );
      }),
    );
  }

  List<AuthorSearchResult> get _visible {
    final List<AuthorSearchResult> all = _authors ?? <AuthorSearchResult>[];
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((AuthorSearchResult a) => a.name.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final List<AuthorSearchResult> visible = _visible;

    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: const HomeAppBar(),
      body: RefreshIndicator(
        color: AppColors.primary600,
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: AppEntrance(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'authors_tab.title'.tr(),
                        style: TextStyle(
                          fontFamily: 'Thmanyah Serif Display',
                          fontSize: 30,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: dark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (_authors != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          'authors_tab.subtitle'.tr(
                            namedArgs: <String, String>{
                              'count': '${_authors!.length}',
                            },
                          ),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: context.appTextSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _SearchField(
                        controller: _search,
                        onChanged: (String v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            if (_error != null && _authors == null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _ErrorState(message: _error!, onRetry: _load),
              )
            else if (_authors == null)
              const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                sliver: _AuthorsShimmer(),
              )
            else if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    'authors_tab.empty'.tr(),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: context.appTextSecondary,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 178,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) => AppEntrance(
                      index: index,
                      child: _AuthorCard(author: visible[index]),
                    ),
                    childCount: visible.length,
                  ),
                ),
              ),
            // Room for the floating bottom bar.
            SliverToBoxAdapter(
              child: SizedBox(
                height: 110 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.appBorder),
      ),
      child: Row(
        children: <Widget>[
          HugeIcon(
            icon: HugeIcons.strokeRoundedSearch01,
            color: context.appTextTertiary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.appTextPrimary,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                hintText: 'authors_tab.search'.tr(),
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: context.appTextTertiary,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (BuildContext context, TextEditingValue value, _) =>
                value.text.isEmpty
                ? const SizedBox(width: 8)
                : IconButton(
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedCancel01,
                      color: context.appTextTertiary,
                      size: 18,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AuthorCard extends StatelessWidget {
  const _AuthorCard({required this.author});

  final AuthorSearchResult author;

  /// Soft tones for the round initial, picked from the name so an author
  /// always gets the same one.
  static const List<List<Color>> _tones = <List<Color>>[
    <Color>[Color(0xFFE6F4EC), Color(0xFF0B8048)],
    <Color>[Color(0xFFFDEBDF), Color(0xFFB4541F)],
    <Color>[Color(0xFFE3F3F1), Color(0xFF0E7C74)],
    <Color>[Color(0xFFEAE7F7), Color(0xFF4B3F9E)],
    <Color>[Color(0xFFFBEFD5), Color(0xFF94650C)],
  ];

  static String _initialOf(String name) {
    const Set<String> skip = <String>{'ابن', 'بن', 'أبو', 'ابو', 'أم', 'عبد'};
    final List<String> words = name.trim().split(RegExp(r'\s+'));
    String word = words.firstWhere(
      (String w) => !skip.contains(w),
      orElse: () => words.isEmpty ? '' : words.first,
    );
    if (word.startsWith('ال') && word.length > 2) word = word.substring(2);
    return word.isEmpty ? '?' : word.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final List<Color> tone =
        _tones[author.name.codeUnits.fold<int>(0, (int a, int b) => a + b) %
            _tones.length];
    final String photo = author.photoUrl?.trim() ?? '';
    final int count = author.totalBooksCount;

    return AppPressable(
      child: Material(
        color: context.appCard,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.pushTo(AppRoutes.authorDetailsPath(author.id)),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: context.appBorder),
            ),
            child: Column(
              children: <Widget>[
                Container(
                  width: 68,
                  height: 68,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dark ? tone[1].withValues(alpha: 0.22) : tone[0],
                  ),
                  child: photo.isNotEmpty
                      ? AppImage(
                          photo,
                          width: 68,
                          height: 68,
                          fit: BoxFit.cover,
                        )
                      : Center(
                          child: Text(
                            _initialOf(author.name),
                            style: TextStyle(
                              fontFamily: 'Thmanyah Serif Display',
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: dark
                                  ? Color.lerp(tone[1], Colors.white, 0.45)
                                  : tone[1],
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 10),
                Text(
                  author.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: context.appTextPrimary,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: dark ? AppColors.surfaceDark : AppColors.primary50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedBook02,
                        color: dark
                            ? AppColors.primary300
                            : AppColors.primary700,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        count == 1
                            ? 'authors_tab.one_book'.tr()
                            : 'authors_tab.books'.tr(
                                namedArgs: <String, String>{'count': '$count'},
                              ),
                        style: AppTextStyles.caption.copyWith(
                          color: dark
                              ? AppColors.primary300
                              : AppColors.primary700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthorsShimmer extends StatelessWidget {
  const _AuthorsShimmer();

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 178,
      ),
      delegate: SliverChildBuilderDelegate(
        (BuildContext context, int index) => Shimmer.fromColors(
          baseColor: dark ? AppColors.outlineDark : AppColors.surface,
          highlightColor: dark ? AppColors.surfaceDark : Colors.white,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
        childCount: 6,
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            message.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: context.appTextSecondary,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(LocalizationConstants.commonRetryKey.tr()),
          ),
        ],
      ),
    );
  }
}
