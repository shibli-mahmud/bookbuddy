// Riverpod notifier for book list pagination and search.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';
import 'package:bookbuddy/core/utils/result.dart';
import 'package:bookbuddy/features/books/data/repositories/book_repository_impl.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';
import 'package:bookbuddy/features/books/domain/usecases/get_books_usecase.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

class BookListState {
  final List<Book> books;
  final bool hasMore;
  final bool isLoadingMore;

  const BookListState({
    required this.books,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  static const empty = BookListState(books: [], hasMore: false);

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

  @override
  Future<BookListState> build() async {
    ref.listen(searchQueryProvider, (previous, next) {
      if (previous != next) {
        if (next.trim().isEmpty) {
          state = const AsyncData(BookListState.empty);
        } else {
          refresh();
        }
      }
    });

    final query = ref.read(searchQueryProvider);
    if (query.trim().isEmpty) {
      return BookListState.empty;
    }
    return _loadFirstPage();
  }

  Future<BookListState> _loadFirstPage() async {
    final query = ref.read(searchQueryProvider).trim();
    if (query.isEmpty) {
      return BookListState.empty;
    }

    _startIndex = 0;
    final useCase = GetBooksUseCase(ref.read(bookRepositoryProvider));
    final result = await useCase(query: query, startIndex: 0);

    return switch (result) {
      Success(:final data) => BookListState(
          books: data,
          hasMore: data.length >= AppConstants.pageSize,
        ),
      ResultFailure(:final failure) => throw failure,
    };
  }

  Future<void> refresh() async {
    if (ref.read(searchQueryProvider).trim().isEmpty) {
      state = const AsyncData(BookListState.empty);
      return;
    }
    state = await AsyncValue.guard(() => _loadFirstPage());
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        ref.read(searchQueryProvider).trim().isEmpty) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));
    _startIndex += AppConstants.pageSize;
    final query = ref.read(searchQueryProvider).trim();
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
