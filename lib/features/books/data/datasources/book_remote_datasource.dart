// Remote data source for Google Books API.

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookbuddy/config/app_config.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';
import 'package:bookbuddy/core/errors/failures.dart';
import 'package:bookbuddy/core/network/dio_client.dart';
import 'package:bookbuddy/features/books/data/datasources/book_mock_data.dart';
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
      return await _fetchFromApi(query: query, startIndex: startIndex);
    } on ServerFailure catch (failure) {
      if (_shouldUseOfflineFallback(failure)) {
        return _offlineFallback(query: query, startIndex: startIndex);
      }
      rethrow;
    } on DioException catch (e) {
      final failure = _mapDioException(e);
      if (_shouldUseOfflineFallback(failure)) {
        return _offlineFallback(query: query, startIndex: startIndex);
      }
      throw failure;
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnknownFailure(e.toString());
    }
  }

  Future<List<BookModel>> _fetchFromApi({
    required String query,
    required int startIndex,
  }) async {
    final queryParams = <String, dynamic>{
      'q': query,
      'startIndex': startIndex,
      'maxResults': AppConstants.pageSize,
    };
    if (AppConfig.instance.hasApiKey) {
      queryParams['key'] = AppConfig.instance.booksApiKey;
    }

    final response = await _dio.get<Map<String, dynamic>>(
      '/volumes',
      queryParameters: queryParams,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode == 429) {
      throw ServerFailure(_quotaExceededMessage());
    }
    if (statusCode != 200) {
      throw ServerFailure('Server error: $statusCode');
    }

    final items = response.data?['items'] as List<dynamic>?;
    if (items == null) return [];

    return items
        .map((item) => BookModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  List<BookModel> _offlineFallback({
    required String query,
    required int startIndex,
  }) {
    if (kDebugMode) {
      debugPrint(
        'BookBuddy: using offline sample books (API quota exceeded or unavailable).',
      );
    }
    return BookMockData.getBooks(query: query, startIndex: startIndex);
  }

  bool _shouldUseOfflineFallback(Failure failure) {
    if (!AppConfig.instance.useOfflineFallback) return false;
    return failure is ServerFailure &&
        failure.message.contains('quota exceeded');
  }

  Failure _mapDioException(DioException e) {
    final status = e.response?.statusCode;
    if (status == 429) {
      return ServerFailure(_quotaExceededMessage());
    }
    if (status != null && status >= 500) {
      return ServerFailure('Server error: $status');
    }
    if (status != null && status >= 400) {
      return ServerFailure('Request failed: $status');
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError) {
      return NetworkFailure(e.message ?? 'Network error');
    }
    return NetworkFailure(e.message ?? 'Network error');
  }

  String _quotaExceededMessage() {
    if (AppConfig.instance.hasApiKey) {
      return 'Google Books API quota exceeded for your API key. Try again tomorrow.';
    }
    return 'Google Books API quota exceeded. Using offline sample books.';
  }
}
