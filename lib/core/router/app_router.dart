// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:frp_gui_client/core/constants/route_constants.dart';
import 'package:frp_gui_client/presentation/screens/home/home_screen.dart';
import 'package:frp_gui_client/presentation/screens/configuration/configuration_screen.dart';
import 'package:frp_gui_client/presentation/screens/logs/logs_screen.dart';
import 'package:frp_gui_client/presentation/screens/settings/settings_screen.dart';
import 'package:frp_gui_client/presentation/screens/help/help_screen.dart';

/// Custom page transition builder for smooth fade animation
Page<dynamic> _buildPageWithFadeTransition(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 200),
  );
}

/// Provider for the application router
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteConstants.home,
    routes: [
      GoRoute(
        path: RouteConstants.home,
        name: 'home',
        pageBuilder: (context, state) =>
            _buildPageWithFadeTransition(context, state, const HomeScreen()),
      ),
      GoRoute(
        path: RouteConstants.configuration,
        name: 'configuration',
        pageBuilder: (context, state) => _buildPageWithFadeTransition(
          context,
          state,
          const ConfigurationScreen(),
        ),
      ),
      GoRoute(
        path: RouteConstants.logs,
        name: 'logs',
        pageBuilder: (context, state) =>
            _buildPageWithFadeTransition(context, state, const LogsScreen()),
      ),
      GoRoute(
        path: RouteConstants.settings,
        name: 'settings',
        pageBuilder: (context, state) => _buildPageWithFadeTransition(
          context,
          state,
          const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: RouteConstants.help,
        name: 'help',
        pageBuilder: (context, state) =>
            _buildPageWithFadeTransition(context, state, const HelpScreen()),
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('错误')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('页面未找到: ${state.uri.path}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go(RouteConstants.home),
                child: const Text('返回首页'),
              ),
            ],
          ),
        ),
      );
    },
  );
});
