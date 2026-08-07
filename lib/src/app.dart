import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/compare/compare_screen.dart';
import 'features/home_shell.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';

class BookshelfApp extends StatelessWidget {
  const BookshelfApp({super.key});

  @override
  Widget build(BuildContext context) {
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
      path: '/compare',
      builder: (context, state) => CompareScreen(
        initialTab:
            state.uri.queryParameters['tab'] == 'missing' ? 1 : 0,
      ),
    ),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
  ],
);
