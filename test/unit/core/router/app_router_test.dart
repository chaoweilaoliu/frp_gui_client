import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/core/constants/route_constants.dart';
import 'package:frp_gui_client/core/router/app_router.dart';
import 'package:go_router/go_router.dart';

void main() {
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
        ProviderScope(
          parent: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.pumpAndSettle();

      // Should show home screen
      expect(find.text('连接状态区域'), findsOneWidget);
    });

    testWidgets('should handle unknown routes with error builder', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);

      await tester.pumpWidget(
        ProviderScope(
          parent: container,
          child: MaterialApp.router(routerConfig: router),
        ),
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
        ProviderScope(
          parent: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      // Navigate to unknown route
      router.go('/unknown-route');
      await tester.pumpAndSettle();

      // Tap return home button
      await tester.tap(find.text('返回首页'));
      await tester.pumpAndSettle();

      // Should be back at home
      expect(find.text('连接状态区域'), findsOneWidget);
    });

    testWidgets('should navigate to all defined routes', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);

      await tester.pumpWidget(
        ProviderScope(
          parent: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      // Test navigation to configuration
      router.go(RouteConstants.configuration);
      await tester.pumpAndSettle();
      expect(find.text('配置列表区域'), findsOneWidget);

      // Test navigation to logs
      router.go(RouteConstants.logs);
      await tester.pumpAndSettle();
      expect(find.text('日志显示区域'), findsOneWidget);

      // Test navigation to settings
      router.go(RouteConstants.settings);
      await tester.pumpAndSettle();
      expect(find.text('设置选项区域'), findsOneWidget);

      // Test navigation back to home
      router.go(RouteConstants.home);
      await tester.pumpAndSettle();
      expect(find.text('连接状态区域'), findsOneWidget);
    });
  });
}
