// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:frp_gui_client/core/constants/route_constants.dart';

/// Bottom navigation bar for mobile platforms
class BottomNavigation extends ConsumerWidget {
  const BottomNavigation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRoute = GoRouterState.of(context).uri.path;

    return NavigationBar(
      selectedIndex: _getSelectedIndex(currentRoute),
      onDestinationSelected: (index) {
        _navigateToRoute(context, index);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: '首页',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: '配置',
        ),
        NavigationDestination(
          icon: Icon(Icons.article_outlined),
          selectedIcon: Icon(Icons.article),
          label: '日志',
        ),
        NavigationDestination(
          icon: Icon(Icons.help_outline),
          selectedIcon: Icon(Icons.help),
          label: '帮助',
        ),
        NavigationDestination(
          icon: Icon(Icons.tune_outlined),
          selectedIcon: Icon(Icons.tune),
          label: '设置',
        ),
      ],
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
