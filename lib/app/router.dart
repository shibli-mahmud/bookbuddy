// GoRouter route definitions for BookBuddy.

import 'package:go_router/go_router.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';
import 'package:bookbuddy/features/books/presentation/pages/book_detail_page.dart';
import 'package:bookbuddy/features/books/presentation/pages/book_list_page.dart';

final goRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const BookListPage(),
    ),
    GoRoute(
      path: '/book/:id',
      builder: (context, state) {
        final book = state.extra as Book;
        return BookDetailPage(book: book);
      },
    ),
  ],
);
