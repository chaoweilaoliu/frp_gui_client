import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/core/theme/app_theme.dart';

/// Color 通道的现代取值方式（避免已废弃的 .red/.green/.blue 访问器）
int redOf(Color c) => (c.r * 255.0).round().clamp(0, 255);
int greenOf(Color c) => (c.g * 255.0).round().clamp(0, 255);
int blueOf(Color c) => (c.b * 255.0).round().clamp(0, 255);

void main() {
  group('AppTheme', () {
    group('Light Theme', () {
      test('should use Material 3', () {
        final theme = AppTheme.lightTheme;
        expect(theme.useMaterial3, true);
      });

      test('should have blue primary color', () {
        final theme = AppTheme.lightTheme;
        expect(theme.colorScheme.primary, isA<Color>());
        // Blue color family check (blue component should be dominant)
        final primary = theme.colorScheme.primary;
        expect(blueOf(primary), greaterThan(redOf(primary)));
        expect(blueOf(primary), greaterThan(greenOf(primary)));
      });

      test('should have light brightness', () {
        final theme = AppTheme.lightTheme;
        expect(theme.colorScheme.brightness, Brightness.light);
      });

      test('card theme should have 12px border radius', () {
        final theme = AppTheme.lightTheme;
        final cardShape = theme.cardTheme.shape as RoundedRectangleBorder;
        final borderRadius = cardShape.borderRadius as BorderRadius;
        expect(borderRadius.topLeft.x, 12.0);
        expect(borderRadius.topRight.x, 12.0);
        expect(borderRadius.bottomLeft.x, 12.0);
        expect(borderRadius.bottomRight.x, 12.0);
      });

      test('card theme should have elevation of 2', () {
        final theme = AppTheme.lightTheme;
        expect(theme.cardTheme.elevation, 2.0);
      });
    });

    group('Dark Theme', () {
      test('should use Material 3', () {
        final theme = AppTheme.darkTheme;
        expect(theme.useMaterial3, true);
      });

      test('should have blue primary color', () {
        final theme = AppTheme.darkTheme;
        expect(theme.colorScheme.primary, isA<Color>());
        // Blue color family check (blue component should be dominant)
        final primary = theme.colorScheme.primary;
        expect(blueOf(primary), greaterThan(redOf(primary)));
        expect(blueOf(primary), greaterThan(greenOf(primary)));
      });

      test('should have dark brightness', () {
        final theme = AppTheme.darkTheme;
        expect(theme.colorScheme.brightness, Brightness.dark);
      });

      test('card theme should have 12px border radius', () {
        final theme = AppTheme.darkTheme;
        final cardShape = theme.cardTheme.shape as RoundedRectangleBorder;
        final borderRadius = cardShape.borderRadius as BorderRadius;
        expect(borderRadius.topLeft.x, 12.0);
        expect(borderRadius.topRight.x, 12.0);
        expect(borderRadius.bottomLeft.x, 12.0);
        expect(borderRadius.bottomRight.x, 12.0);
      });

      test('card theme should have elevation of 2', () {
        final theme = AppTheme.darkTheme;
        expect(theme.cardTheme.elevation, 2.0);
      });
    });

    group('Theme Consistency', () {
      test('both themes should have same card border radius', () {
        final lightTheme = AppTheme.lightTheme;
        final darkTheme = AppTheme.darkTheme;

        final lightCardShape =
            lightTheme.cardTheme.shape as RoundedRectangleBorder;
        final darkCardShape =
            darkTheme.cardTheme.shape as RoundedRectangleBorder;

        final lightBorderRadius = lightCardShape.borderRadius as BorderRadius;
        final darkBorderRadius = darkCardShape.borderRadius as BorderRadius;

        expect(lightBorderRadius.topLeft.x, darkBorderRadius.topLeft.x);
      });

      test('both themes should have same card elevation', () {
        final lightTheme = AppTheme.lightTheme;
        final darkTheme = AppTheme.darkTheme;

        expect(lightTheme.cardTheme.elevation, darkTheme.cardTheme.elevation);
      });
    });
  });
}
