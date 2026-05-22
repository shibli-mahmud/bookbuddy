// Remote data source for Google Books API.

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookbuddy/core/constants/api_keys.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';
import 'package:bookbuddy/core/errors/failures.dart';
import 'package:bookbuddy/core/network/dio_client.dart';
import 'package:bookbuddy/features/books/data/models/book_model.dart';

final bookRemoteDataSourceProvider = Provider<BookRemoteDataSource>((ref) {
  return BookRemoteDataSource(ref.watch(dioProvider));
});

class BookRemoteDataSource {
  final Dio _dio;

  BookRemoteDataSource(this._dio);

  Future<List<BookModel>> getBooks({
    required String query,
    required int startIndex,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/volumes',
        queryParameters: {
          'q': query,
          'startIndex': startIndex,
          'maxResults': AppConstants.pageSize,
          'key': googleBooksApiKey,
        },
      );

      if (response.statusCode != 200) {
        throw ServerFailure('Server error: ${response.statusCode}');
      }

      final items = response.data?['items'] as List<dynamic>?;
      if (items == null) return [];

      return items
          .map((item) => BookModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw NetworkFailure(e.message ?? 'Network error');
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnknownFailure(e.toString());
    }
  }
}
