import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/architecture/result.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';
import '../../../books/books.dart';
import '../../../libraries/libraries.dart';
import '../../../onboarding/onboarding.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery});

  /// Searches for this straight away, e.g. an author tapped on the home page.
  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final GetBooksUseCase _getBooks = sl<GetBooksUseCase>();
  final AuthorsRepository _authorsRepository = sl<AuthorsRepository>();
  final LibrariesRepository _librariesRepository = sl<LibrariesRepository>();
  final List<String> _recent = <String>[];
  List<Category> _topics = const <Category>[];
  Timer? _debounce;
  List<Book> _books = const <Book>[];
  List<AuthorSearchResult> _authors = const <AuthorSearchResult>[];
  List<LibrarySearchEntity> _libraries = const <LibrarySearchEntity>[];
  bool _loading = false;
  String? _error;
  int _filter = 0; // 0 all, 1 books, 2 authors, 3 libraries

  @override
  void initState() {
    super.initState();
    _loadTopics();
    final String query = widget.initialQuery?.trim() ?? '';
    if (query.isNotEmpty) {
      _controller.text = query;
      _search(query);
    } else {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focusNode.requestFocus(),
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Only categories that have books in the app's language, so that no topic
  /// leads to an empty page.
  Future<void> _loadTopics() async {
    if (!sl.isRegistered<LoadCategoriesUseCase>()) return;
    final Future<Either<Failure, List<Book>>> booksFuture = _getBooks(
      const GetBooksParams(),
    );
    final List<Category> categories = (await sl<LoadCategoriesUseCase>()())
        .getOrElse((_) => const <Category>[]);
    final Set<String> used = (await booksFuture)
        .getOrElse((_) => const <Book>[])
        .map((Book book) => book.categoryId)
        .toSet();
    if (!mounted) return;
    setState(() {
      _topics = categories
          .where((Category category) => used.contains(category.id))
          .toList();
    });
  }

  void _changed(String value) {
    setState(() {});
    _debounce?.cancel();
    final String query = value.trim();
    if (query.isEmpty) {
      setState(() {
        _books = const <Book>[];
        _authors = const <AuthorSearchResult>[];
        _libraries = const <LibrarySearchEntity>[];
        _loading = false;
        _error = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(query));
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<Object> results = await Future.wait<Object>(<Future<Object>>[
        _getBooks(GetBooksParams(query: query)),
        _authorsRepository.searchAuthors(query),
        _librariesRepository.searchLibraries(
          searchTerm: query,
          pageNumber: 1,
          pageSize: 10,
        ),
      ]);
      if (!mounted || query != _controller.text.trim()) return;
      List<Book> books = const <Book>[];
      List<AuthorSearchResult> authors = const <AuthorSearchResult>[];
      List<LibrarySearchEntity> libraries = const <LibrarySearchEntity>[];
      String? error;
      (results[0] as Either<Failure, List<Book>>).fold(
        (Failure failure) => error = failure.message,
        (List<Book> value) => books = value,
      );
      (results[1] as Result<AuthorSearchPage>).fold(
        (failure) => error ??= failure.message,
        (page) => authors = page.items,
      );
      (results[2] as Result<LibrarySearchPage>).fold(
        (failure) => error ??= failure.message,
        (page) => libraries = page.items,
      );
      setState(() {
        _books = books;
        _authors = authors;
        _libraries = libraries;
        _loading = false;
        _error = books.isEmpty && authors.isEmpty && libraries.isEmpty
            ? error
            : null;
        if (!_recent.contains(query)) _recent.insert(0, query);
      });
    } catch (error) {
      if (!mounted || query != _controller.text.trim()) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  void _run(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
    _focusNode.unfocus();
    _changed(text);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasQuery = _controller.text.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: context.appBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: <Widget>[
                  _RoundButton(
                    icon: context.isRTL
                        ? HugeIcons.strokeRoundedArrowRight01
                        : HugeIcons.strokeRoundedArrowLeft01,
                    onTap: context.back,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppSearchField(
                      controller: _controller,
                      focusNode: _focusNode,
                      hint: LocalizationConstants.searchHintKey.tr(),
                      onChanged: _changed,
                      onClear: () {
                        _controller.clear();
                        _changed('');
                        _focusNode.requestFocus();
                      },
                    ),
                  ),
                ],
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: hasQuery
                  ? _FilterBar(
                      key: const ValueKey<String>('filters'),
                      selected: _filter,
                      counts: <int>[
                        _books.length + _authors.length + _libraries.length,
                        _books.length,
                        _authors.length,
                        _libraries.length,
                      ],
                      onSelected: (int i) => setState(() => _filter = i),
                    )
                  : const SizedBox.shrink(),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: KeyedSubtree(
                  key: ValueKey<String>(
                    '${_controller.text.trim().isEmpty}-$_loading-$_filter-${_error != null}',
                  ),
                  child: _content(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content() {
    if (_controller.text.trim().isEmpty) return _initialContent();
    if (_loading) return const _ResultsShimmer();
    if (_error != null) {
      return _Message(
        icon: HugeIcons.strokeRoundedWifiDisconnected02,
        title: LocalizationConstants.errorsNoInternetMessageKey.tr(),
        action: TextButton.icon(
          onPressed: () => _search(_controller.text.trim()),
          icon: const Icon(Icons.refresh_rounded),
          label: Text(LocalizationConstants.commonRetryKey.tr()),
        ),
      );
    }
    final bool showBooks = (_filter == 0 || _filter == 1) && _books.isNotEmpty;
    final bool showAuthors =
        (_filter == 0 || _filter == 2) && _authors.isNotEmpty;
    final bool showLibraries =
        (_filter == 0 || _filter == 3) && _libraries.isNotEmpty;
    if (!showBooks && !showAuthors && !showLibraries) {
      return _Message(
        icon: HugeIcons.strokeRoundedSearchRemove,
        title: 'search.no_results'.tr(),
        subtitle: 'search.no_results_hint'.tr(),
      );
    }
    final double bottom = 28 + MediaQuery.paddingOf(context).bottom;
    return ListView(
      padding: EdgeInsets.fromLTRB(0, 4, 0, bottom),
      physics: const BouncingScrollPhysics(),
      children: <Widget>[
        if (showBooks) ...<Widget>[
          _SectionTitle('search.books'.tr(), _books.length),
          if (_filter == 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 12,
                runSpacing: 18,
                children: _books
                    .map((Book b) => _BookResult(book: b, compact: true))
                    .toList(),
              ),
            )
          else
            SizedBox(
              height: 214,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _books.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, int i) => AppEntrance(
                  index: i < 5 ? i : 0,
                  child: _BookResult(book: _books[i]),
                ),
              ),
            ),
          const SizedBox(height: 22),
        ],
        if (showAuthors) ...<Widget>[
          _SectionTitle('search.authors'.tr(), _authors.length),
          ..._authors.map(_authorTile),
          const SizedBox(height: 22),
        ],
        if (showLibraries) ...<Widget>[
          _SectionTitle('search.libraries'.tr(), _libraries.length),
          ..._libraries.map(_libraryTile),
        ],
      ],
    );
  }

  static const List<Color> _topicColors = <Color>[
    Color(0xFFF28C5B),
    Color(0xFF4B3F9E),
    Color(0xFF14A098),
    Color(0xFF0F9D58),
    Color(0xFF3A6EA5),
  ];

  List<List<dynamic>> _topicIcon(String name) => switch (name) {
    'History' => HugeIcons.strokeRoundedPyramid,
    'Philosophy' => HugeIcons.strokeRoundedBrain02,
    'Poetry' || 'Novels' => HugeIcons.strokeRoundedQuillWrite02,
    'Mystery' => HugeIcons.strokeRoundedSearch01,
    _ => HugeIcons.strokeRoundedBookOpen01,
  };

  Widget _initialContent() {
    final bool arabic = context.locale.languageCode == 'ar';
    final List<(String, List<List<dynamic>>, Color, VoidCallback)> topics =
        <(String, List<List<dynamic>>, Color, VoidCallback)>[
          for (int i = 0; i < _topics.length; i++)
            (
              arabic ? _topics[i].nameAr : _topics[i].nameEn,
              _topicIcon(_topics[i].nameEn),
              _topicColors[i % _topicColors.length],
              () => _run(arabic ? _topics[i].nameAr : _topics[i].nameEn),
            ),
        ];
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        28 + MediaQuery.paddingOf(context).bottom,
      ),
      physics: const BouncingScrollPhysics(),
      children: <Widget>[
        if (_recent.isNotEmpty) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _Heading(LocalizationConstants.searchRecentKey.tr()),
              ),
              TextButton(
                onPressed: () => setState(_recent.clear),
                child: Text('search.clear'.tr()),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recent.take(8).map((String q) {
              return _Pill(
                icon: HugeIcons.strokeRoundedClock01,
                label: q,
                onTap: () => _run(q),
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
        ],
        if (topics.isNotEmpty) _Heading('search.explore'.tr()),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.3,
          children: <Widget>[
            for (int i = 0; i < topics.length; i++)
              AppEntrance(
                index: i,
                child: _TopicTile(
                  label: topics[i].$1,
                  icon: topics[i].$2,
                  color: topics[i].$3,
                  onTap: topics[i].$4,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _authorTile(AuthorSearchResult author) {
    return _ResultRow(
      leading: _Initial(name: author.name),
      title: author.name,
      subtitle: '${author.totalBooksCount} ${'search.books'.tr()}',
      onTap: () => context.pushTo(AppRoutes.authorDetailsPath(author.id)),
    );
  }

  Widget _libraryTile(LibrarySearchEntity library) {
    return _ResultRow(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 52,
          height: 52,
          child: (library.logoUrl ?? '').isEmpty
              ? ColoredBox(
                  color: context.appSubtleSurface,
                  child: const Icon(Icons.store_outlined),
                )
              : AppImage(
                  library.logoUrl!,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorWidget: const Icon(Icons.store_outlined),
                ),
        ),
      ),
      title: library.name,
      subtitle: library.location ?? '',
      onTap: () => context.pushTo(
        '/libraries/${library.id}',
        extra: LibraryEntity(
          id: library.id,
          libraryName: library.name,
          location: library.location ?? '',
          libraryImage: library.logoUrl ?? '',
          headerImage: '',
          email: '',
        ),
      ),
    );
  }
}

/// The app's search field: a soft card with a search icon, a clear button
/// and an emerald ring when focused. Used by search and the home bar.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final bool focused = widget.focusNode.hasFocus;
    final bool dark = context.isDark;
    final Color ring = dark ? AppColors.primary300 : AppColors.primary600;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 52,
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: focused ? ring : context.appBorder,
          width: focused ? 1.6 : 1,
        ),
        boxShadow: focused
            ? <BoxShadow>[
                BoxShadow(color: ring.withValues(alpha: 0.18), blurRadius: 14),
              ]
            : null,
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(width: 14),
          HugeIcon(
            icon: HugeIcons.strokeRoundedSearch01,
            color: focused ? ring : context.appTextTertiary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              onChanged: widget.onChanged,
              textInputAction: TextInputAction.search,
              cursorColor: ring,
              style: TextStyle(fontSize: 15, color: context.appTextPrimary),
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: widget.hint,
                hintStyle: TextStyle(
                  fontSize: 15,
                  color: context.appTextTertiary,
                ),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: widget.controller.text.isEmpty
                ? const SizedBox(width: 12)
                : IconButton(
                    key: const ValueKey<String>('clear'),
                    onPressed: widget.onClear,
                    icon: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: context.appSubtleSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: context.appTextSecondary,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final List<List<dynamic>> icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appSubtleSurface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: HugeIcon(
              icon: icon,
              color: context.appTextPrimary,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.counts,
    required this.onSelected,
    super.key,
  });

  final int selected;
  final List<int> counts;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final List<String> labels = <String>[
      'search.all'.tr(),
      'search.books'.tr(),
      'search.authors'.tr(),
      'search.libraries'.tr(),
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) {
          final bool on = i == selected;
          return GestureDetector(
            onTap: () => onSelected(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? AppColors.primary600 : context.appCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: on ? AppColors.primary600 : context.appBorder,
                ),
              ),
              child: Text(
                counts[i] > 0 ? '${labels[i]}  ${counts[i]}' : labels[i],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  color: on ? Colors.white : context.appTextSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Thmanyah Serif Display',
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: context.appTextPrimary,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.count);

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.primary600,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          _Heading(title),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: TextStyle(fontSize: 14, color: context.appTextTertiary),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.onTap});

  final List<List<dynamic>> icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appCard,
      shape: StadiumBorder(side: BorderSide(color: context.appBorder)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              HugeIcon(icon: icon, color: context.appTextTertiary, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(fontSize: 14, color: context.appTextPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final List<List<dynamic>> icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    return AppPressable(
      child: Material(
        color: color.withValues(alpha: dark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: HugeIcon(icon: icon, color: Colors.white, size: 20),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: context.appTextPrimary,
                    ),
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

class _BookResult extends StatelessWidget {
  const _BookResult({required this.book, this.compact = false});

  final Book book;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double w = compact ? 100 : 112;
    final double h = w * 1.42;
    return GestureDetector(
      onTap: () =>
          context.pushTo(AppRoutes.bookDetailsPath(book.listingId, book.id)),
      child: SizedBox(
        width: w + 6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppBook3D(
              width: w,
              height: h,
              angle: -0.26,
              coverUrl: book.displayCover,
              child: AppImage(
                book.displayCover,
                width: w,
                height: h,
                fit: BoxFit.cover,
                errorWidget: ColoredBox(color: context.appSubtleSurface),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: context.appTextPrimary,
              ),
            ),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: context.appTextTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final String n = name.trim();
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.primary600.withValues(
          alpha: context.isDark ? 0.22 : 0.12,
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          n.isEmpty ? '?' : n.characters.first,
          style: TextStyle(
            fontFamily: 'Thmanyah Serif Display',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: context.isDark ? AppColors.primary300 : AppColors.primary700,
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: context.appCard,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.appBorder),
            ),
            child: Row(
              children: <Widget>[
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.appTextPrimary,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.appTextSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                HugeIcon(
                  icon: context.isRTL
                      ? HugeIcons.strokeRoundedArrowLeft01
                      : HugeIcons.strokeRoundedArrowRight01,
                  color: context.appTextTertiary,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final List<List<dynamic>> icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: context.appSubtleSurface,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: HugeIcon(
                  icon: icon,
                  color: context.appTextTertiary,
                  size: 34,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.appTextPrimary,
              ),
            ),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: context.appTextSecondary),
              ),
            ],
            if (action != null) ...<Widget>[
              const SizedBox(height: 10),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultsShimmer extends StatelessWidget {
  const _ResultsShimmer();

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    return Shimmer.fromColors(
      baseColor: dark ? AppColors.outlineDark : AppColors.surface,
      highlightColor: dark ? AppColors.surfaceDark : Colors.white,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Row(
            children: List<Widget>.generate(
              3,
              (_) => Container(
                width: 104,
                height: 150,
                margin: const EdgeInsetsDirectional.only(end: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          for (int i = 0; i < 3; i++)
            Container(
              height: 72,
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
        ],
      ),
    );
  }
}
