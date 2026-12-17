import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/data_sources/library_tabs_remote_data_source.dart';
import '../../domain/entities/library_book_entity.dart';

/// The library screen's tabs, in the order the tab bar shows them.
enum LibraryTab { general, profile, branches, books, audio }

/// A section of [LibraryTabsState] that loads on its own.
class Section<T> {
  const Section({this.loading = false, this.data, this.error});

  final bool loading;
  final T? data;
  final String? error;

  bool get isIdle => !loading && data == null && error == null;
}

/// Book filter on the Books tab: all, digital (1) or printed (2).
enum BookFormatFilter {
  all(null),
  digital(1),
  printed(2);

  const BookFormatFilter(this.code);
  final int? code;
}

class LibraryTabsState {
  const LibraryTabsState({
    this.tab = LibraryTab.general,
    this.profile = const Section<LibraryProfile>(),
    this.authors = const Section<List<LibraryAuthor>>(),
    this.branches = const Section<List<LibraryBranch>>(),
    this.audiobooks = const Section<List<Audiobook>>(),
    this.books = const Section<List<LibraryBookEntity>>(),
    this.bookFilter = BookFormatFilter.all,
    this.booksHasMore = false,
  });

  final LibraryTab tab;
  final Section<LibraryProfile> profile;
  final Section<List<LibraryAuthor>> authors;
  final Section<List<LibraryBranch>> branches;
  final Section<List<Audiobook>> audiobooks;
  final Section<List<LibraryBookEntity>> books;
  final BookFormatFilter bookFilter;
  final bool booksHasMore;

  LibraryTabsState copyWith({
    LibraryTab? tab,
    Section<LibraryProfile>? profile,
    Section<List<LibraryAuthor>>? authors,
    Section<List<LibraryBranch>>? branches,
    Section<List<Audiobook>>? audiobooks,
    Section<List<LibraryBookEntity>>? books,
    BookFormatFilter? bookFilter,
    bool? booksHasMore,
  }) {
    return LibraryTabsState(
      tab: tab ?? this.tab,
      profile: profile ?? this.profile,
      authors: authors ?? this.authors,
      branches: branches ?? this.branches,
      audiobooks: audiobooks ?? this.audiobooks,
      books: books ?? this.books,
      bookFilter: bookFilter ?? this.bookFilter,
      booksHasMore: booksHasMore ?? this.booksHasMore,
    );
  }
}

/// Loads each tab's data the first time the tab is opened.
class LibraryTabsCubit extends Cubit<LibraryTabsState> {
  LibraryTabsCubit({
    required this.libraryId,
    required LibraryTabsRemoteDataSource dataSource,
  }) : _source = dataSource,
       super(const LibraryTabsState());

  final String libraryId;
  final LibraryTabsRemoteDataSource _source;
  int _booksPage = 1;
  bool _loadingMoreBooks = false;

  void select(LibraryTab tab) {
    emit(state.copyWith(tab: tab));
    switch (tab) {
      case LibraryTab.general:
        break;
      case LibraryTab.profile:
        if (state.profile.isIdle || state.profile.error != null) loadProfile();
        if (state.authors.isIdle || state.authors.error != null) loadAuthors();
      case LibraryTab.branches:
        if (state.branches.isIdle || state.branches.error != null) {
          loadBranches();
        }
      case LibraryTab.books:
        if (state.books.isIdle || state.books.error != null) loadBooks();
      case LibraryTab.audio:
        if (state.audiobooks.isIdle || state.audiobooks.error != null) {
          loadAudiobooks();
        }
    }
  }

  Future<void> loadProfile() async {
    emit(state.copyWith(profile: const Section<LibraryProfile>(loading: true)));
    final Section<LibraryProfile> result = await _guard(
      () => _source.getProfile(libraryId),
    );
    if (!isClosed) emit(state.copyWith(profile: result));
  }

  Future<void> loadAuthors() async {
    emit(
      state.copyWith(
        authors: const Section<List<LibraryAuthor>>(loading: true),
      ),
    );
    final Section<List<LibraryAuthor>> result = await _guard(
      () => _source.getAuthors(libraryId),
    );
    if (!isClosed) emit(state.copyWith(authors: result));
  }

  Future<void> loadBranches() async {
    emit(
      state.copyWith(
        branches: const Section<List<LibraryBranch>>(loading: true),
      ),
    );
    final Section<List<LibraryBranch>> result = await _guard(
      () => _source.getBranches(libraryId),
    );
    if (!isClosed) emit(state.copyWith(branches: result));
  }

  Future<void> loadAudiobooks() async {
    emit(
      state.copyWith(audiobooks: const Section<List<Audiobook>>(loading: true)),
    );
    final Section<List<Audiobook>> result = await _guard(
      () => _source.getAudiobooks(libraryId),
    );
    if (!isClosed) emit(state.copyWith(audiobooks: result));
  }

  void filterBooks(BookFormatFilter filter) {
    if (filter == state.bookFilter && state.books.data != null) return;
    emit(state.copyWith(bookFilter: filter));
    loadBooks();
  }

  Future<void> loadBooks() async {
    _booksPage = 1;
    final BookFormatFilter filter = state.bookFilter;
    emit(
      state.copyWith(
        books: const Section<List<LibraryBookEntity>>(loading: true),
      ),
    );
    try {
      final page = await _source.getBooks(
        libraryId,
        page: 1,
        format: filter.code,
      );
      // A newer filter was picked while this one loaded.
      if (isClosed || state.bookFilter != filter) return;
      emit(
        state.copyWith(
          books: Section<List<LibraryBookEntity>>(data: page.items),
          booksHasMore: page.hasMore,
        ),
      );
    } catch (error) {
      if (isClosed || state.bookFilter != filter) return;
      emit(
        state.copyWith(
          books: Section<List<LibraryBookEntity>>(error: _message(error)),
        ),
      );
    }
  }

  Future<void> loadMoreBooks() async {
    final List<LibraryBookEntity>? current = state.books.data;
    if (_loadingMoreBooks || !state.booksHasMore || current == null) return;
    _loadingMoreBooks = true;
    final BookFormatFilter filter = state.bookFilter;
    try {
      final page = await _source.getBooks(
        libraryId,
        page: _booksPage + 1,
        format: filter.code,
      );
      if (isClosed || state.bookFilter != filter) return;
      _booksPage += 1;
      final Set<String> seen = current
          .map((LibraryBookEntity b) => b.listingId)
          .toSet();
      emit(
        state.copyWith(
          books: Section<List<LibraryBookEntity>>(
            data: <LibraryBookEntity>[
              ...current,
              ...page.items.where(
                (LibraryBookEntity b) => !seen.contains(b.listingId),
              ),
            ],
          ),
          booksHasMore: page.hasMore,
        ),
      );
    } catch (_) {
      // Keep what is shown; scrolling again retries.
    } finally {
      _loadingMoreBooks = false;
    }
  }

  Future<Section<T>> _guard<T>(Future<T> Function() load) async {
    try {
      return Section<T>(data: await load());
    } catch (error) {
      return Section<T>(error: _message(error));
    }
  }

  static String _message(Object error) {
    final String text = error.toString();
    return text.length > 160 ? '${text.substring(0, 160)}…' : text;
  }
}
