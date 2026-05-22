// Riverpod notifier for book list pagination and search.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';
import 'package:bookbuddy/core/utils/result.dart';
import 'package:bookbuddy/features/books/data/repositories/book_repository_impl.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';
import 'package:bookbuddy/features/books/domain/usecases/get_books_usecase.dart';

final searchQueryProvider = StateProvider<String>(
  (ref) => AppConstants.defaultQuery,
);

class BookListState {
  final List<Book> books;
  final bool hasMore;
  final bool isLoadingMore;

  const BookListState({
    required this.books,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  BookListState copyWith({
    List<Book>? books,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return BookListState(
      books: books ?? this.books,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class BookListNotifier extends AsyncNotifier<BookListState> {
  int _startIndex = 0;
  bool _isLoadingFirstPage = false;
  bool _isRefreshing = false;

  @override
  Future<BookListState> build() async {
    ref.listen(searchQueryProvider, (previous, next) {
      if (previous != null && previous != next) {
        refresh();
      }
    });
    return _loadFirstPage();
  }

  Future<BookListState> _loadFirstPage() async {
    if (_isLoadingFirstPage) {
      return state.valueOrNull ??
          const BookListState(books: [], hasMore: false);
    }
    _isLoadingFirstPage = true;
    try {
      _startIndex = 0;
      final query = ref.read(searchQueryProvider);
      final useCase = GetBooksUseCase(ref.read(bookRepositoryProvider));
      final result = await useCase(query: query, startIndex: 0);

      return switch (result) {
        Success(:final data) => BookListState(
            books: data,
            hasMore: data.length >= AppConstants.pageSize,
          ),
        ResultFailure(:final failure) => throw failure,
      };
    } finally {
      _isLoadingFirstPage = false;
    }
  }

  Future<void> refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    try {
      state = await AsyncValue.guard(() => _loadFirstPage());
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));
    _startIndex += AppConstants.pageSize;
    final query = ref.read(searchQueryProvider);
    final useCase = GetBooksUseCase(ref.read(bookRepositoryProvider));
    final result = await useCase(query: query, startIndex: _startIndex);

    switch (result) {
      case Success(:final data):
        state = AsyncData(
          BookListState(
            books: [...current.books, ...data],
            hasMore: data.length >= AppConstants.pageSize,
          ),
        );
      case ResultFailure(:final failure):
        state = AsyncError(failure, StackTrace.current);
    }
  }
}

final bookListNotifierProvider =
    AsyncNotifierProvider<BookListNotifier, BookListState>(
  BookListNotifier.new,
);
