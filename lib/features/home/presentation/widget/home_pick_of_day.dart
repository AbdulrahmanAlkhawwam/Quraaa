import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/shared.dart';
import '../../domain/entities/home_book_entity.dart';

/// The hero of the home page: one book a day on a card in its cover's own
/// colour, the book floating in 3D so it can be turned with a finger.
class HomePickOfDay extends StatelessWidget {
  const HomePickOfDay({super.key, required this.books, this.onOpen});

  /// The pick rotates through these, one per day.
  final List<HomeBookEntity> books;
  final ValueChanged<HomeBookEntity>? onOpen;

  static const double _height = 216;

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const _PickPlaceholder();
    final DateTime now = DateTime.now();
    final int day = now.difference(DateTime(now.year)).inDays;
    final HomeBookEntity book = books[day % books.length];
    final String url = book.coverImageUrl.trim();
    return FutureBuilder<Color?>(
      future: url.isEmpty ? Future<Color?>.value() : CoverTone.of(url),
      initialData: url.isEmpty ? null : CoverTone.cached(url),
      builder: (BuildContext context, AsyncSnapshot<Color?> snap) =>
          _card(context, book, snap.data),
    );
  }

  /// A two-stop gradient in the cover's own hue, dark enough for white text.
  static List<Color> _toneGradient(Color tone, bool dark) {
    final HSLColor hsl = HSLColor.fromColor(tone);
    final double sat = hsl.saturation.clamp(0.18, 0.55);
    final double top = dark ? 0.26 : 0.36;
    return <Color>[
      hsl.withSaturation(sat).withLightness(top).toColor(),
      hsl.withSaturation(sat).withLightness(top - 0.12).toColor(),
    ];
  }

  Widget _card(BuildContext context, HomeBookEntity book, Color? tone) {
    final bool dark = context.isDark;
    final List<Color> colors = tone == null
        ? (dark
              ? const <Color>[AppColors.primary700, AppColors.primary800]
              : const <Color>[AppColors.primary500, AppColors.primary700])
        : _toneGradient(tone, dark);
    final Color accent = colors.last;

    return AppPressable(
      child: GestureDetector(
        onTap: () => onOpen?.call(book),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          height: _height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: colors,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: accent.withValues(alpha: dark ? 0.0 : 0.35),
                blurRadius: 30,
                spreadRadius: -8,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              // Soft rings behind the book.
              PositionedDirectional(
                end: -50,
                top: -40,
                child: _Ring(size: 230, alpha: 0.07),
              ),
              PositionedDirectional(
                end: 10,
                bottom: -70,
                child: _Ring(size: 160, alpha: 0.05),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(22, 20, 12, 20),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'home.pick_of_day'.tr(),
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Thmanyah Serif Display',
                              fontSize: 23,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFF7F5EF),
                            ),
                          ),
                          if (book.author.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              book.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: const Color(
                                  0xFFF7F5EF,
                                ).withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Container(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              16,
                              9,
                              12,
                              9,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  'home.read_now'.tr(),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                HugeIcon(
                                  icon: context.isRTL
                                      ? HugeIcons.strokeRoundedArrowLeft02
                                      : HugeIcons.strokeRoundedArrowRight02,
                                  color: accent,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 128,
                      child: Center(
                        child: AppBook3DInteractive(
                          width: 100,
                          height: 146,
                          restAngle: -0.46,
                          coverUrl: book.coverImageUrl,
                          child: book.coverImageUrl.isEmpty
                              ? const ColoredBox(color: AppColors.primary400)
                              : AppImage(
                                  book.coverImageUrl,
                                  width: 100,
                                  height: 146,
                                  fit: BoxFit.cover,
                                  errorWidget: const ColoredBox(
                                    color: AppColors.primary400,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: alpha),
          width: 28,
        ),
      ),
    );
  }
}

class _PickPlaceholder extends StatelessWidget {
  const _PickPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.appSubtleSurface,
      highlightColor: context.appCard,
      child: Container(
        height: HomePickOfDay._height,
        decoration: BoxDecoration(
          color: context.appSubtleSurface,
          borderRadius: BorderRadius.circular(28),
        ),
      ),
    );
  }
}

/// Authors behind the books on the page; tapping one searches for them.
class HomeAuthorsRow extends StatelessWidget {
  const HomeAuthorsRow({super.key, required this.books, this.onAuthorTap});

  final List<HomeBookEntity> books;
  final ValueChanged<String>? onAuthorTap;

  @override
  Widget build(BuildContext context) {
    final Map<String, int> counts = <String, int>{};
    for (final HomeBookEntity b in books) {
      final String name = b.author.trim();
      if (name.isNotEmpty) counts[name] = (counts[name] ?? 0) + 1;
    }
    if (counts.isEmpty) return const SizedBox.shrink();
    final List<String> authors = counts.keys.take(12).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        HomeSectionTitle(title: 'home.authors'.tr()),
        const SizedBox(height: AppSpacing.spacing14),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
            ),
            itemCount: authors.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int i) {
              final String name = authors[i];
              return AppEntrance(
                index: i < 6 ? i : 6,
                axis: Axis.horizontal,
                child: AppPressable(
                  child: GestureDetector(
                    onTap: () => onAuthorTap?.call(name),
                    child: SizedBox(
                      width: 72,
                      child: Column(
                        children: <Widget>[
                          _AuthorAvatar(name: name, seed: i),
                          const SizedBox(height: 8),
                          Text(
                            name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: context.appTextPrimary,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  const _AuthorAvatar({required this.name, required this.seed});

  final String name;
  final int seed;

  static const List<List<Color>> _tones = <List<Color>>[
    <Color>[AppColors.primary100, AppColors.primary700],
    <Color>[AppColors.goldSoft, AppColors.woodBrown],
    <Color>[AppColors.primary50, AppColors.primary800],
    <Color>[AppColors.surface, AppColors.primary600],
  ];

  /// The letter that identifies the author: skips kinship words such as
  /// "ابن" or "أبو" and the Arabic article, so ابن خلدون gives خ.
  static String _initialOf(String name) {
    const Set<String> skip = <String>{'ابن', 'بن', 'أبو', 'ابو', 'أم', 'عبد'};
    final List<String> words = name
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    String word = words.firstWhere(
      (String w) => !skip.contains(w),
      orElse: () => words.isEmpty ? '?' : words.first,
    );
    if (word.startsWith('ال') && word.length > 2) word = word.substring(2);
    return word.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> tone = _tones[seed % _tones.length];
    final String initial = _initialOf(name);
    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.isDark ? tone[1].withValues(alpha: 0.35) : tone[0],
        border: Border.all(
          color: context.isDark ? Colors.white12 : Colors.white,
          width: 3,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.3 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontFamily: 'Thmanyah Serif Display',
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: context.isDark ? Colors.white : tone[1],
        ),
      ),
    );
  }
}

/// Section heading shared by the home page: a sand bookmark and the title.
class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppSpacing.spacing10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleLarge.copyWith(
                fontFamily: 'Thmanyah Serif Display',
                fontWeight: FontWeight.w500,
                color: context.isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.libraryGreen,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
