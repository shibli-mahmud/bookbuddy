// Offline sample books used when the Google Books API quota is exceeded.

import 'package:bookbuddy/core/constants/app_constants.dart';
import 'package:bookbuddy/features/books/data/models/book_model.dart';

class BookMockData {
  static final List<Map<String, dynamic>> _volumes = [
    _volume(
      'mock1',
      'Clean Code',
      ['Robert C. Martin'],
      'A handbook of agile software craftsmanship.',
      '2008',
      'https://books.google.com/books/content?id=1',
    ),
    _volume(
      'mock2',
      'The Pragmatic Programmer',
      ['Andrew Hunt', 'David Thomas'],
      'Your journey to mastery.',
      '1999',
      'https://books.google.com/books/content?id=2',
    ),
    _volume(
      'mock3',
      'Design Patterns',
      ['Erich Gamma', 'Richard Helm'],
      'Elements of reusable object-oriented software.',
      '1994',
      'https://books.google.com/books/content?id=3',
    ),
    _volume(
      'mock4',
      'Introduction to Algorithms',
      ['Thomas H. Cormen'],
      'A comprehensive update of the leading algorithms text.',
      '2009',
      'https://books.google.com/books/content?id=4',
    ),
    _volume(
      'mock5',
      'Structure and Interpretation of Computer Programs',
      ['Harold Abelson', 'Gerald Jay Sussman'],
      'Classic MIT programming text.',
      '1996',
      'https://books.google.com/books/content?id=5',
    ),
    _volume(
      'mock6',
      'JavaScript: The Good Parts',
      ['Douglas Crockford'],
      'Unearthing the excellence in JavaScript.',
      '2008',
      'https://books.google.com/books/content?id=6',
    ),
    _volume(
      'mock7',
      'You Don\'t Know JS',
      ['Kyle Simpson'],
      'Deep dive into the core mechanisms of JavaScript.',
      '2015',
      'https://books.google.com/books/content?id=7',
    ),
    _volume(
      'mock8',
      'Fluent Python',
      ['Luciano Ramalho'],
      'Clear, concise, and effective programming.',
      '2015',
      'https://books.google.com/books/content?id=8',
    ),
    _volume(
      'mock9',
      'Python Crash Course',
      ['Eric Matthes'],
      'A hands-on, project-based introduction to programming.',
      '2019',
      'https://books.google.com/books/content?id=9',
    ),
    _volume(
      'mock10',
      'Head First Design Patterns',
      ['Eric Freeman', 'Elisabeth Robson'],
      'A brain-friendly guide to design patterns.',
      '2004',
      'https://books.google.com/books/content?id=10',
    ),
    _volume(
      'mock11',
      'Refactoring',
      ['Martin Fowler'],
      'Improving the design of existing code.',
      '2018',
      'https://books.google.com/books/content?id=11',
    ),
    _volume(
      'mock12',
      'The Mythical Man-Month',
      ['Frederick P. Brooks Jr.'],
      'Essays on software engineering.',
      '1995',
      'https://books.google.com/books/content?id=12',
    ),
    _volume(
      'mock13',
      'Code Complete',
      ['Steve McConnell'],
      'A practical handbook of software construction.',
      '2004',
      'https://books.google.com/books/content?id=13',
    ),
    _volume(
      'mock14',
      'Working Effectively with Legacy Code',
      ['Michael Feathers'],
      'Strategies for dealing with large, untested code bases.',
      '2004',
      'https://books.google.com/books/content?id=14',
    ),
    _volume(
      'mock15',
      'Domain-Driven Design',
      ['Eric Evans'],
      'Tackling complexity in the heart of software.',
      '2003',
      'https://books.google.com/books/content?id=15',
    ),
    _volume(
      'mock16',
      'Cracking the Coding Interview',
      ['Gayle Laakmann McDowell'],
      '189 programming questions and solutions.',
      '2015',
      'https://books.google.com/books/content?id=16',
    ),
    _volume(
      'mock17',
      'Programming Rust',
      ['Jim Blandy', 'Jason Orendorff'],
      'Fast, safe systems development.',
      '2021',
      'https://books.google.com/books/content?id=17',
    ),
    _volume(
      'mock18',
      'Effective Java',
      ['Joshua Bloch'],
      'Best practices for the Java platform.',
      '2018',
      'https://books.google.com/books/content?id=18',
    ),
    _volume(
      'mock19',
      'C Programming Language',
      ['Brian W. Kernighan', 'Dennis M. Ritchie'],
      'The definitive guide to C.',
      '1988',
      'https://books.google.com/books/content?id=19',
    ),
    _volume(
      'mock20',
      'Art of Computer Programming',
      ['Donald E. Knuth'],
      'Fundamental algorithms and techniques.',
      '1997',
      'https://books.google.com/books/content?id=20',
    ),
    _volume(
      'mock21',
      'Computer Networking: A Top-Down Approach',
      ['James F. Kurose', 'Keith W. Ross'],
      'Introduction to networking concepts.',
      '2017',
      'https://books.google.com/books/content?id=21',
    ),
    _volume(
      'mock22',
      'Database System Concepts',
      ['Abraham Silberschatz'],
      'Comprehensive database fundamentals.',
      '2019',
      'https://books.google.com/books/content?id=22',
    ),
    _volume(
      'mock23',
      'Operating System Concepts',
      ['Abraham Silberschatz'],
      'Core OS principles and design.',
      '2018',
      'https://books.google.com/books/content?id=23',
    ),
    _volume(
      'mock24',
      'Artificial Intelligence: A Modern Approach',
      ['Stuart Russell', 'Peter Norvig'],
      'Leading AI textbook.',
      '2020',
      'https://books.google.com/books/content?id=24',
    ),
    _volume(
      'mock25',
      'Deep Learning',
      ['Ian Goodfellow', 'Yoshua Bengio'],
      'Foundations of neural networks.',
      '2016',
      'https://books.google.com/books/content?id=25',
    ),
  ];

  static Map<String, dynamic> _volume(
    String id,
    String title,
    List<String> authors,
    String description,
    String publishedDate,
    String thumbnail,
  ) {
    return {
      'id': id,
      'volumeInfo': {
        'title': title,
        'authors': authors,
        'description': description,
        'publishedDate': publishedDate,
        'imageLinks': {'thumbnail': thumbnail},
      },
    };
  }

  static List<BookModel> getBooks({
    required String query,
    required int startIndex,
  }) {
    final normalized = query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? _volumes
        : _volumes.where((volume) {
            final info = volume['volumeInfo'] as Map<String, dynamic>;
            final title = (info['title'] as String).toLowerCase();
            final authors = (info['authors'] as List<dynamic>)
                .map((a) => (a as String).toLowerCase())
                .join(' ');
            return title.contains(normalized) ||
                authors.contains(normalized) ||
                normalized == 'programming';
          }).toList();

    final page = filtered
        .skip(startIndex)
        .take(AppConstants.pageSize)
        .map((json) => BookModel.fromJson(json))
        .toList();
    return page;
  }
}
