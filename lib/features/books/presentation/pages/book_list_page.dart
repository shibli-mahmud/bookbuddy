// Book list screen with search, pagination, and pull-to-refresh.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bookbuddy/config/app_config.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';
import 'package:bookbuddy/core/errors/failures.dart';
import 'package:bookbuddy/features/books/presentation/notifiers/book_list_notifier.dart';
import 'package:bookbuddy/features/books/presentation/widgets/book_card.dart';
import 'package:bookbuddy/features/books/presentation/widgets/error_view.dart';
import 'package:bookbuddy/features/books/presentation/widgets/loading_shimmer.dart';

class BookListPage extends ConsumerStatefulWidget {
  const BookListPage({super.key});

  @override
  ConsumerState<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends ConsumerState<BookListPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController(
    text: AppConstants.defaultQuery,
  );
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
      return;
    }
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(bookListNotifierProvider.notifier).loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      ref.read(searchQueryProvider.notifier).state = value;
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookListAsync = ref.watch(bookListNotifierProvider);
    final flavor = AppConfig.instance.flavorName;
    final isDev = flavor == 'dev';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Text('BookBuddy'),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isDev
                    ? const Color(0xFFF4A800)
                    : const Color(0xFF2ECC71),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isDev ? 'DEV' : 'PROD',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search books...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: bookListAsync.when(
              loading: () {
                final previous = bookListAsync.valueOrNull;
                if (previous != null && previous.books.isNotEmpty) {
                  return _buildBookList(previous);
                }
                return const LoadingShimmer();
              },
              error: (error, _) => ErrorView(
                message: error is Failure
                    ? error.message
                    : error.toString(),
                onRetry: () =>
                    ref.invalidate(bookListNotifierProvider),
              ),
              data: (state) {
                if (state.books.isEmpty) {
                  return const Center(child: Text('No books found.'));
                }
                return _buildBookList(state);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookList(BookListState state) {
    return RefreshIndicator(
      onRefresh: () => ref.read(bookListNotifierProvider.notifier).refresh(),
      child: ListView.builder(
        controller: _scrollController,
        itemCount: state.books.length + 1,
        itemBuilder: (context, index) {
          if (index == state.books.length) {
            if (state.isLoadingMore) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            if (!state.hasMore) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: Text('No more books')),
              );
            }
            return const SizedBox.shrink();
          }
          final book = state.books[index];
          return BookCard(
            book: book,
            onTap: () => context.go('/book/${book.id}', extra: book),
          );
        },
      ),
    );
  }
}
