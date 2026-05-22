// Riverpod notifier for recently viewed books stored in Hive.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';
import 'package:bookbuddy/features/books/data/models/book_model.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';

class RecentViewedNotifier extends AsyncNotifier<List<Book>> {
  static const _listKey = 'recent_list';

  Box get _box => Hive.box(AppConstants.recentViewedBox);

  @override
  Future<List<Book>> build() async {
    return _readAll();
  }

  List<Book> _readAll() {
    final raw = _box.get(_listKey);
    if (raw == null) return [];

    final list = json.decode(raw as String) as List<dynamic>;
    return list
        .map((item) => BookModel.fromJson(item as Map<String, dynamic>).toEntity())
        .toList();
  }

  Future<void> addViewed(Book book) async {
    final updated = [
      book,
      ..._readAll().where((b) => b.id != book.id),
    ].take(AppConstants.maxRecentViewed).toList();

    final encoded = json.encode(
      updated.map((b) => BookModel.fromEntity(b).toJson()).toList(),
    );
    await _box.put(_listKey, encoded);
    state = AsyncData(updated);
  }
}

final recentViewedNotifierProvider =
    AsyncNotifierProvider<RecentViewedNotifier, List<Book>>(
  RecentViewedNotifier.new,
);
