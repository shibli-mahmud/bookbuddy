// BookRepository implementation delegating to remote data source.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookbuddy/core/errors/failures.dart' as errors;
import 'package:bookbuddy/core/utils/result.dart';
import 'package:bookbuddy/features/books/data/datasources/book_remote_datasource.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';
import 'package:bookbuddy/features/books/domain/repositories/book_repository.dart';

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepositoryImpl(ref.watch(bookRemoteDataSourceProvider));
});

class BookRepositoryImpl implements BookRepository {
  final BookRemoteDataSource _remoteDataSource;

  BookRepositoryImpl(this._remoteDataSource);

  @override
  Future<Result<List<Book>>> getBooks({
    required String query,
    required int startIndex,
  }) {
    return _fetchBooks(query: query, startIndex: startIndex);
  }

  @override
  Future<Result<List<Book>>> searchBooks({
    required String query,
    required int startIndex,
  }) {
    return _fetchBooks(query: query, startIndex: startIndex);
  }

  Future<Result<List<Book>>> _fetchBooks({
    required String query,
    required int startIndex,
  }) async {
    try {
      final models = await _remoteDataSource.getBooks(
        query: query,
        startIndex: startIndex,
      );
      return Success(models.map((m) => m.toEntity()).toList());
    } on errors.Failure catch (failure) {
      return ResultFailure(failure);
    } catch (e) {
      return ResultFailure(errors.UnknownFailure(e.toString()));
    }
  }
}
