// Use case for fetching paginated books.

import 'package:bookbuddy/core/utils/result.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';
import 'package:bookbuddy/features/books/domain/repositories/book_repository.dart';

/// Delegates book fetching to the repository.
class GetBooksUseCase {
  final BookRepository _repository;

  GetBooksUseCase(this._repository);

  Future<Result<List<Book>>> call({
    required String query,
    required int startIndex,
  }) {
    return _repository.getBooks(query: query, startIndex: startIndex);
  }
}
