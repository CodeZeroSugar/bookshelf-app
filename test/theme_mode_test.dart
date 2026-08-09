import 'package:bookshelf/src/core/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;

  Future<void> setUpContainer() async {
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
  }

  test('defaults to system when unset', () async {
    SharedPreferences.setMockInitialValues({});
    await setUpContainer();
    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('set persists the choice', () async {
    SharedPreferences.setMockInitialValues({});
    await setUpContainer();
    await container.read(themeModeProvider.notifier).set(ThemeMode.dark);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'dark');
  });

  test('restores a stored choice', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'light'});
    await setUpContainer();
    expect(container.read(themeModeProvider), ThemeMode.light);
  });
}
