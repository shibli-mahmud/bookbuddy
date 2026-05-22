// Abstract repository contract for book data access.

import 'package:bookbuddy/core/utils/result.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';

/// Fetches and searches books from a remote source.
abstract class BookRepository {
  Future<Result<List<Book>>> getBooks({
    required String query,
    required int startIndex,
  });

  Future<Result<List<Book>>> searchBooks({
    required String query,
    required int startIndex,
  });
}
