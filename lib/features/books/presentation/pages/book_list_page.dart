// Home screen with search, recently viewed, and favorites.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bookbuddy/config/app_config.dart';
import 'package:bookbuddy/core/errors/failures.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';
import 'package:bookbuddy/features/books/presentation/notifiers/book_list_notifier.dart';
import 'package:bookbuddy/features/books/presentation/notifiers/favorites_notifier.dart';
import 'package:bookbuddy/features/books/presentation/notifiers/recent_viewed_notifier.dart';
import 'package:bookbuddy/features/books/presentation/widgets/book_card.dart';
import 'package:bookbuddy/features/books/presentation/widgets/book_grid_card.dart';
import 'package:bookbuddy/features/books/presentation/widgets/compact_book_tile.dart';
import 'package:bookbuddy/features/books/presentation/widgets/error_view.dart';
import 'package:bookbuddy/features/books/presentation/widgets/loading_shimmer.dart';

class BookListPage extends ConsumerStatefulWidget {
  const BookListPage({super.key});

  @override
  ConsumerState<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends ConsumerState<BookListPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (!position.hasContentDimensions) return;
    if (ref.read(searchQueryProvider).trim().isEmpty) return;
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

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).state = '';
  }

  void _openBook(Book book) {
    context.push('/book/${book.id}', extra: book);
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
    final searchQuery = ref.watch(searchQueryProvider);
    final isSearching = searchQuery.trim().isNotEmpty;
    final bookListAsync = ref.watch(bookListNotifierProvider);
    final recentAsync = ref.watch(recentViewedNotifierProvider);
    final favoritesAsync = ref.watch(favoritesNotifierProvider);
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
      body: RefreshIndicator(
        onRefresh: () async {
          if (isSearching) {
            await ref.read(bookListNotifierProvider.notifier).refresh();
          }
          ref.invalidate(recentViewedNotifierProvider);
          ref.invalidate(favoritesNotifierProvider);
        },
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText:
                        'Search by title, author, or keyword (e.g. flutter, fiction)',
                    hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: isSearching
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _clearSearch,
                            tooltip: 'Clear search',
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                ),
              ),
            ),
            if (isSearching) ..._buildSearchSlivers(bookListAsync),
            SliverToBoxAdapter(
              child: _sectionHeader('Recently Viewed', Icons.history),
            ),
            _buildRecentSliver(recentAsync),
            SliverToBoxAdapter(
              child: _sectionHeader('Favorites', Icons.bookmark),
            ),
            _buildFavoritesSliver(favoritesAsync),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF1A73E8)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSearchSlivers(AsyncValue<BookListState> bookListAsync) {
    return [
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            'Search Results',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A73E8),
            ),
          ),
        ),
      ),
      bookListAsync.when(
        loading: () => const SliverToBoxAdapter(
          child: SizedBox(height: 280, child: LoadingShimmer()),
        ),
        error: (error, _) => SliverToBoxAdapter(
          child: SizedBox(
            height: 200,
            child: ErrorView(
              message: error is Failure ? error.message : error.toString(),
              onRetry: () => ref.invalidate(bookListNotifierProvider),
            ),
          ),
        ),
        data: (state) {
          if (state.books.isEmpty) {
            return const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No books found.')),
              ),
            );
          }
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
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
                  onTap: () => _openBook(book),
                );
              },
              childCount: state.books.length + 1,
            ),
          );
        },
      ),
    ];
  }

  Widget _buildRecentSliver(AsyncValue<List<Book>> recentAsync) {
    return recentAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: SizedBox(
          height: 180,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('Could not load recently viewed books.'),
        ),
      ),
      data: (books) {
        if (books.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Books you open will appear here.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }
        return SliverToBoxAdapter(
          child: SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: books.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final book = books[index];
                return CompactBookTile(
                  book: book,
                  onTap: () => _openBook(book),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildFavoritesSliver(AsyncValue<List<Book>> favoritesAsync) {
    return favoritesAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('Could not load favorites.'),
        ),
      ),
      data: (books) {
        if (books.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Tap the bookmark icon on a book to save it here.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.62,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final book = books[index];
                return BookGridCard(
                  book: book,
                  onTap: () => _openBook(book),
                );
              },
              childCount: books.length,
            ),
          ),
        );
      },
    );
  }
}
