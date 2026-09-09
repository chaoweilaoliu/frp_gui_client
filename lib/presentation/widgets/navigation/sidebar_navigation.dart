// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:frp_gui_client/core/constants/route_constants.dart';

/// 侧边栏导航（桌面端）
class SidebarNavigation extends ConsumerWidget {
  const SidebarNavigation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRoute = GoRouterState.of(context).uri.path;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [const Color(0xFF1A237E), const Color(0xFF0D47A1)]
              : [const Color(0xFF1976D2), const Color(0xFF2196F3)],
        ),
      ),
      child: NavigationRail(
        selectedIndex: _getSelectedIndex(currentRoute),
        onDestinationSelected: (index) {
          _navigateToRoute(context, index);
        },
        labelType: NavigationRailLabelType.all,
        backgroundColor: Colors.transparent,
        indicatorColor: Colors.white.withValues(alpha: 0.2),
        selectedIconTheme: const IconThemeData(color: Colors.white, size: 28),
        unselectedIconTheme: IconThemeData(
          color: Colors.white.withValues(alpha: 0.7),
          size: 24,
        ),
        selectedLabelTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
        ),
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: Text('首页'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: Text('配置'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article),
            label: Text('日志'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.help_outline),
            selectedIcon: Icon(Icons.help),
            label: Text('帮助'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: Text('设置'),
          ),
        ],
      ),
    );
  }

  int _getSelectedIndex(String route) {
    switch (route) {
      case RouteConstants.home:
        return 0;
      case RouteConstants.configuration:
        return 1;
      case RouteConstants.logs:
        return 2;
      case RouteConstants.help:
        return 3;
      case RouteConstants.settings:
        return 4;
      default:
        return 0;
    }
  }

  void _navigateToRoute(BuildContext context, int index) {
    final routes = [
      RouteConstants.home,
      RouteConstants.configuration,
      RouteConstants.logs,
      RouteConstants.help,
      RouteConstants.settings,
    ];
    context.go(routes[index]);
  }
}
