import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/books_repository.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'open_library.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final booksRepositoryProvider = Provider<BooksRepository>((ref) {
  return BooksRepository(ref.watch(appDatabaseProvider));
});

final openLibraryClientProvider = Provider<OpenLibraryClient>((ref) {
  return OpenLibraryClient();
});

final countsProvider =
    FutureProvider<Counts>((ref) => ref.watch(booksRepositoryProvider).counts());

final allCheckProvider = FutureProvider<List<CheckEntry>>(
    (ref) => ref.watch(booksRepositoryProvider).allCheckAgainst());

final allLibraryProvider = FutureProvider<List<LibraryEntry>>(
    (ref) => ref.watch(booksRepositoryProvider).allLibrary());

final matchesProvider = FutureProvider<List<Match>>(
    (ref) => ref.watch(booksRepositoryProvider).matches());

final missingProvider = FutureProvider<List<CheckEntry>>(
    (ref) => ref.watch(booksRepositoryProvider).missing());

final allWishlistsProvider = FutureProvider<List<Wishlist>>(
    (ref) => ref.watch(booksRepositoryProvider).allWishlists());

final wishlistCountsProvider = FutureProvider<List<WishlistCount>>(
    (ref) => ref.watch(booksRepositoryProvider).wishlistCounts());

final wishlistMembershipsProvider = FutureProvider<Map<int, List<int>>>(
    (ref) => ref.watch(booksRepositoryProvider).wishlistMemberships());
