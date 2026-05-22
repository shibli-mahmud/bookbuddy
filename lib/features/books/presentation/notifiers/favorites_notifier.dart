// Riverpod notifier for Hive-backed favorite books.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';
import 'package:bookbuddy/features/books/data/models/book_model.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';

class FavoritesNotifier extends AsyncNotifier<List<Book>> {
  Box get _box => Hive.box(AppConstants.favoritesBox);

  @override
  Future<List<Book>> build() async {
    return _readAll();
  }

  List<Book> _readAll() {
    return _box.values
        .map((value) {
          final map = json.decode(value as String) as Map<String, dynamic>;
          return BookModel.fromJson(map).toEntity();
        })
        .toList();
  }

  Future<void> toggleFavorite(Book book) async {
    if (isFavorite(book.id)) {
      await _box.delete(book.id);
    } else {
      await _box.put(
        book.id,
        json.encode(BookModel.fromEntity(book).toJson()),
      );
    }
    state = AsyncData(_readAll());
  }

  bool isFavorite(String bookId) => _box.containsKey(bookId);
}

final favoritesNotifierProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<Book>>(
  FavoritesNotifier.new,
);
