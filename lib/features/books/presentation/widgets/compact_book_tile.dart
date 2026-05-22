// Compact horizontal tile for recently viewed books.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:bookbuddy/features/books/domain/entities/book.dart';

class CompactBookTile extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const CompactBookTile({
    super.key,
    required this.book,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: book.thumbnail != null && book.thumbnail!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: book.thumbnail!,
                      width: 110,
                      height: 150,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => _placeholder(),
                      errorWidget: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(height: 6),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 110,
      height: 150,
      color: Colors.grey[300],
      child: const Icon(Icons.menu_book, color: Colors.grey),
    );
  }
}
