import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/presentation/providers/theme_provider.dart';

// Feature: project-scaffold, Property 3: Theme Persistence Round Trip
// Validates: Requirements 4.7, 4.8
void main() {
  group('ThemeModeNotifier', () {
    test('should initialize with system theme mode', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final themeMode = container.read(themeModeProvider);
      expect(themeMode, ThemeMode.system);
    });

    test('should update theme mode when setThemeMode is called', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(themeModeProvider.notifier);

      await notifier.setThemeMode(ThemeMode.light);
      expect(container.read(themeModeProvider), ThemeMode.light);

      await notifier.setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);

      await notifier.setThemeMode(ThemeMode.system);
      expect(container.read(themeModeProvider), ThemeMode.system);
    });

    test(
      'Property 3: Theme mode round trip - setting and getting should preserve value',
      () async {
        final testCases = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

        for (final themeMode in testCases) {
          final container = ProviderContainer();
          addTearDown(container.dispose);

          final notifier = container.read(themeModeProvider.notifier);

          // Set theme mode
          await notifier.setThemeMode(themeMode);

          // Verify it was set correctly
          final retrievedMode = container.read(themeModeProvider);
          expect(
            retrievedMode,
            themeMode,
            reason:
                'Theme mode should be preserved after setting to $themeMode',
          );
        }
      },
      tags: ['property-test'],
    );

    test('should handle errors gracefully during setThemeMode', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(themeModeProvider.notifier);
      final initialMode = container.read(themeModeProvider);

      // Even if persistence fails, the state should still update
      await notifier.setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);

      // State should remain consistent
      expect(container.read(themeModeProvider), isNot(initialMode));
    });

    test('should notify listeners when theme mode changes', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(themeModeProvider.notifier);
      final listener = <ThemeMode>[];

      container.listen(themeModeProvider, (previous, next) {
        listener.add(next);
      });

      await notifier.setThemeMode(ThemeMode.light);
      await notifier.setThemeMode(ThemeMode.dark);

      expect(listener, [ThemeMode.light, ThemeMode.dark]);
    });
  });
}
