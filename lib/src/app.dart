import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/providers.dart';
import 'features/compare/compare_screen.dart';
import 'features/home_shell.dart';
import 'features/lists/wishlist_books_screen.dart';
import 'features/search/search_screen.dart';
import 'features/settings/changelog_screen.dart';
import 'features/settings/help_screen.dart';
import 'features/settings/settings_screen.dart';

class BookshelfApp extends ConsumerWidget {
  const BookshelfApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seed = const Color(0xFF3F51B5);
    return MaterialApp.router(
      title: 'Bookshelf',
      theme: ThemeData(
        colorSchemeSeed: seed,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: seed,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeShell()),
    GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
    GoRoute(
      path: '/wishlist',
      builder: (context, state) => WishlistBooksScreen(
        scope: state.extra as WishlistScope? ??
            const WishlistScope.all(title: 'All Wishlist Books'),
      ),
    ),
    GoRoute(
      path: '/compare',
      builder: (context, state) => CompareScreen(
        initialTab:
            state.uri.queryParameters['tab'] == 'missing' ? 1 : 0,
      ),
    ),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    GoRoute(path: '/help', builder: (_, _) => const HelpScreen()),
    GoRoute(path: '/changelog', builder: (_, _) => const ChangelogScreen()),
  ],
);
