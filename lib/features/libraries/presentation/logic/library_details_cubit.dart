import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/architecture/result.dart';
import '../../domain/repositories/library_details_repository.dart';
import '../../domain/use_cases/get_library_books_use_case.dart';
import '../../domain/entities/library_book_entity.dart';
import 'library_details_state.dart';

class LibraryDetailsCubit extends Cubit<LibraryDetailsState> {
  LibraryDetailsCubit({
    required this.libraryId,
    required GetLibraryBooksUseCase getLibraryBooksUseCase,
    int pageSize = _defaultPageSize,
  }) : _getLibraryBooksUseCase = getLibraryBooksUseCase,
       _pageSize = pageSize,
       super(const LibraryDetailsState());

  static const int _defaultPageSize = 10;

  final String libraryId;
  final int _pageSize;
  final GetLibraryBooksUseCase _getLibraryBooksUseCase;

  int _page = 1;
  bool _loadingMore = false;

  Future<void> loadBooks() async {
    _page = 1;
    emit(state.copyWith(status: LibraryDetailsStatus.loading));

    final result = await _fetch(1);
    if (isClosed) return;

    switch (result) {
      case Success<LibraryBooksPage>(value: final LibraryBooksPage page):
        emit(
          state.copyWith(
            status: LibraryDetailsStatus.success,
            books: page.items,
            hasMore: page.hasNextPage,
            errorMessage: null,
          ),
        );
      case ResultFailure<LibraryBooksPage>(message: final String message):
        emit(
          state.copyWith(
            status: LibraryDetailsStatus.error,
            errorMessage: message,
          ),
        );
    }
  }

  /// Appends the next page; called as the books row nears its end.
  Future<void> loadMore() async {
    if (_loadingMore ||
        !state.hasMore ||
        state.status != LibraryDetailsStatus.success) {
      return;
    }
    _loadingMore = true;
    final result = await _fetch(_page + 1);
    _loadingMore = false;
    if (isClosed) return;
    if (result case Success<LibraryBooksPage>(
      value: final LibraryBooksPage page,
    )) {
      _page += 1;
      final Set<String> seen = state.books
          .map((book) => book.listingId)
          .toSet();
      emit(
        state.copyWith(
          books: <LibraryBookEntity>[
            ...state.books,
            ...page.items.where((book) => !seen.contains(book.listingId)),
          ],
          hasMore: page.hasNextPage,
        ),
      );
    }
    // A failed next page keeps what is shown; scrolling again retries.
  }

  Future<Result<LibraryBooksPage>> _fetch(int pageNumber) {
    return _getLibraryBooksUseCase(
      GetLibraryBooksParams(
        libraryId: libraryId,
        pageNumber: pageNumber,
        pageSize: _pageSize,
        searchTerm: '',
        sortBy: '',
        sortDescending: false,
      ),
    );
  }
}
