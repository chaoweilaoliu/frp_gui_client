import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/core/constants/route_constants.dart';
import 'package:frp_gui_client/core/router/app_router.dart';
import 'package:frp_gui_client/presentation/screens/home/home_screen.dart';
import 'package:frp_gui_client/presentation/screens/configuration/configuration_screen.dart';
import 'package:frp_gui_client/presentation/screens/logs/logs_screen.dart';
import 'package:frp_gui_client/presentation/screens/settings/settings_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

void main() {
  // 设置页的主题 Provider 会直接打开 Hive box，测试中需提供临时目录
  late Directory tempDir;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('frp_router_test');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('AppRouter', () {
    test('should create router instance', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);

      expect(router, isA<GoRouter>());
    });

    testWidgets('should start at home route', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);

      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );

      await tester.pumpAndSettle();

      // Should show home screen
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('should handle unknown routes with error builder', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);

      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );

      // Navigate to unknown route
      router.go('/unknown-route');
      await tester.pumpAndSettle();

      // Should show error page
      expect(find.text('页面未找到: /unknown-route'), findsOneWidget);
      expect(find.text('返回首页'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('should navigate back to home from error page', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);

      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );

      // Navigate to unknown route
      router.go('/unknown-route');
      await tester.pumpAndSettle();

      // Tap return home button
      await tester.tap(find.text('返回首页'));
      await tester.pumpAndSettle();

      // Should be back at home
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('should navigate to all defined routes', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);

      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );

      // Test navigation to configuration
      router.go(RouteConstants.configuration);
      await tester.pumpAndSettle();
      expect(find.byType(ConfigurationScreen), findsOneWidget);

      // Test navigation to logs
      router.go(RouteConstants.logs);
      await tester.pumpAndSettle();
      expect(find.byType(LogsScreen), findsOneWidget);

      // Test navigation to settings
      router.go(RouteConstants.settings);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      // Test navigation back to home
      router.go(RouteConstants.home);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });
}
