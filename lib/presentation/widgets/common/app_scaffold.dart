// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:frp_gui_client/presentation/widgets/navigation/sidebar_navigation.dart';
import 'package:frp_gui_client/presentation/widgets/navigation/bottom_navigation.dart';
import 'package:frp_gui_client/presentation/widgets/common/custom_title_bar.dart';

/// Common scaffold widget for all screens
///
/// Provides consistent layout with platform-specific navigation
class AppScaffold extends StatelessWidget {
  final Widget body;
  final String title;

  const AppScaffold({super.key, required this.body, required this.title});

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktopPlatform();

    return Scaffold(
      appBar: isDesktop ? null : AppBar(title: Text(title)),
      body: isDesktop
          ? Column(
              children: [
                const CustomTitleBar(),
                Expanded(
                  child: Row(
                    children: [
                      const SidebarNavigation(),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Text(
                                title,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                            ),
                            Expanded(child: body),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : body,
      bottomNavigationBar: isDesktop ? null : const BottomNavigation(),
    );
  }

  bool _isDesktopPlatform() {
    return Platform.isWindows || Platform.isLinux;
  }
}
