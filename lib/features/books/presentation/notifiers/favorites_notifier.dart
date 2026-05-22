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
    return _box.keys
        .map((key) {
          final value = _box.get(key);
          if (value == null) return null;
          final map = json.decode(value as String) as Map<String, dynamic>;
          return BookModel.fromJson(map).toEntity();
        })
        .whereType<Book>()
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

  bool isFavorite(String bookId) {
    final books = state.valueOrNull;
    if (books != null) {
      return books.any((book) => book.id == bookId);
    }
    return _box.containsKey(bookId);
  }
}

final favoritesNotifierProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<Book>>(
  FavoritesNotifier.new,
);

final favoriteIdsProvider = Provider<Set<String>>((ref) {
  return ref.watch(favoritesNotifierProvider).maybeWhen(
        data: (books) => books.map((b) => b.id).toSet(),
        orElse: () => {},
      );
});
