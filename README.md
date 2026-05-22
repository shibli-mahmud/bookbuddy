# BookBuddy 📚

A Flutter mobile app that lets you browse, search, and save books using the Google Books API.
---

## Screenshots

### Demo
![Demo](screenshots/screen_record.gif)

### Book Detail
![Book Detail](screenshots/book_detail.jpeg)

### Search
![Search](screenshots/search.jpeg)

### Favorites
![Favorites](screenshots/favorites.jpeg)



---

## Features

- 📖 Browse books fetched from the Google Books API
- 🔍 Search books by title or author with debounced API calls
- 📄 Paginated infinite scroll (20 books per page)
- 🔄 Pull-to-refresh on the book list
- 📋 Book detail screen with title, authors, description, and publish date
- ❤️ Favorites — save books locally with Hive (persists across sessions)
- 🕐 Recently viewed — horizontal scrollable list of last visited books
- 🌍 Two app flavors: **dev** and **prod** with different base URLs

---

## Tech Stack

| Package | Version | Purpose |
|---|---|---|
| flutter_riverpod | ^2.5.1 | State management |
| riverpod_annotation | ^2.3.5 | Code generation for providers |
| dio | ^5.4.3 | HTTP client |
| hive_flutter | ^1.1.0 | Local storage for favorites |
| go_router | ^13.2.0 | Navigation |
| cached_network_image | ^3.3.1 | Book cover images with caching |
| shimmer | ^3.0.0 | Loading placeholder animations |
| freezed_annotation | ^2.4.1 | Immutable data models |
| json_annotation | ^4.9.0 | JSON serialization |

---

## Architecture

The project follows **Clean Architecture** with three strict layers. Dependencies only point inward: `Presentation → Domain ← Data`

```
lib/
├── core/                          # Shared utilities (Dio, failures, constants)
├── features/
│   └── books/
│       ├── data/                  # Models, datasources, repository implementations
│       ├── domain/                # Entities, abstract repositories, use cases
│       └── presentation/          # Riverpod notifiers, pages, widgets
├── app/                           # Router and MaterialApp setup
└── config/                        # AppConfig flavor singleton
```

### Layer Responsibilities

- **Domain** — Pure Dart only. Entities, abstract `BookRepository`, and use cases. No Flutter, no external packages.
- **Data** — `BookModel` (JSON parsing), `BookRemoteDataSource` (Dio), `BookRepositoryImpl`. Converts models to domain entities.
- **Presentation** — Riverpod `AsyncNotifier` classes, Flutter pages, reusable widgets.

---

## State Management

**Riverpod** with `riverpod_annotation` (code generation):

| Provider | Type | Responsibility |
|---|---|---|
| `bookListNotifierProvider` | `AsyncNotifier<BookListState>` | Paginated book list + search + refresh |
| `favoritesNotifierProvider` | `AsyncNotifier<List<Book>>` | Hive-persisted favorites |
| `recentlyViewedProvider` | `StateNotifier<List<Book>>` | In-session recently viewed books |
| `searchQueryProvider` | `StateProvider<String>` | Drives search and re-triggers book list |

---

## Flavor Setup

Two flavors are implemented using separate entry points with a shared `AppConfig` singleton initialized before `runApp()`.

| Flavor | Entry Point | Base URL |
|---|---|---|
| dev | `flavors/main_dev.dart` | `https://www.googleapis.com/books/v1` |
| prod | `flavors/main_prod.dart` | `https://books.googleapis.com/books/v1` |

The `AppConfig.instance.baseUrl` is injected into the Dio client via Riverpod, so switching flavors automatically switches the API base URL. The AppBar displays a **DEV** or **PROD** badge so the active flavor is always visible.

---

## Setup Instructions

### Prerequisites

- Flutter **3.41.4** or higher (project built with Flutter **3.41.4**)
- Dart 3.x
- Android Studio or VS Code with Flutter extension
- A Google Books API key (free — see below)

### 1. Clone the Repository

```bash
git clone https://github.com/shibli-mahmud/bookbuddy.git
cd bookbuddy
```

### 2. API Key Setup

The Google Books API key is not committed to this repository for security reasons.

```bash
# Copy the example file
cp lib/core/constants/api_keys.dart.example lib/core/constants/api_keys.dart
```

Then open `lib/core/constants/api_keys.dart` and replace `YOUR_GOOGLE_BOOKS_API_KEY_HERE` with your actual key.

To get a free API key:
1. Go to [console.cloud.google.com](https://console.cloud.google.com)
2. Create a project → Enable **Books API**
3. Go to **Credentials → Create API Key**

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run Code Generation

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 5. Run the App

**Dev flavor:**
```bash
flutter run -t flavors/main_dev.dart
```

**Prod flavor:**
```bash
flutter run -t flavors/main_prod.dart
```

---

## Error Handling

- **Loading state** — shimmer placeholder cards shown on first load
- **Error state** — centered error message with a "Try Again" button
- **Empty state** — "No books found." message when results are empty
- **Network timeout** — caught as `NetworkFailure` and surfaced to the UI
- **API errors** — non-2xx responses caught as `ServerFailure`
- **No internet** — graceful error view, retry restores the list

---

## Bonus Features

- ❤️ **Favorites** — tap the bookmark icon on any book to save it. Favorites are stored with Hive and persist across app restarts. Viewable as a vertical scrollable list.
- 🔍 **Search** — search bar with 400ms debounce calls the Google Books API search endpoint. Results are paginated just like the main list.
- 🕐 **Recently Viewed** — a horizontal scrollable card row shows books you have tapped on in the current session.

---

## Project Structure

```
bookbuddy/
├── flavors/
│   ├── main_dev.dart
│   └── main_prod.dart
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart
│   │   │   ├── api_keys.dart          ← gitignored (you create this)
│   │   │   └── api_keys.dart.example  ← committed (template)
│   │   ├── errors/failures.dart
│   │   ├── network/dio_client.dart
│   │   └── utils/result.dart
│   ├── features/books/
│   │   ├── data/
│   │   │   ├── datasources/book_remote_datasource.dart
│   │   │   ├── models/book_model.dart
│   │   │   └── repositories/book_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/book.dart
│   │   │   ├── repositories/book_repository.dart
│   │   │   └── usecases/get_books_usecase.dart
│   │   └── presentation/
│   │       ├── notifiers/
│   │       ├── pages/
│   │       └── widgets/
│   ├── app/
│   │   ├── app.dart
│   │   └── router.dart
│   └── config/app_config.dart
├── .gitignore
├── pubspec.yaml
└── README.md
```

---

## Author

Built by **Md Mahmudul Hasan Shibli**