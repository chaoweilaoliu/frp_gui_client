// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/core/utils/app_logger.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';
import 'package:frp_gui_client/presentation/providers/connection_provider.dart';
import 'package:frp_gui_client/presentation/providers/settings_provider.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

/// 应用生命周期管理器
///
/// 职责：
/// - 拦截窗口关闭：按设置最小化到托盘或退出（退出前断开 FRP 连接）
/// - 维护系统托盘（图标、菜单、点击行为）
/// - 应用真正退出时的清理工作
class AppLifecycleManager extends StatefulWidget {
  final Widget child;

  const AppLifecycleManager({super.key, required this.child});

  @override
  State<AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends State<AppLifecycleManager>
    with WidgetsBindingObserver, WindowListener, TrayListener {
  static const String _menuItemShow = 'show';
  static const String _menuItemExit = 'exit';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    windowManager.addListener(this);
    trayManager.addListener(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    super.dispose();
  }

  Future<void> _init() async {
    try {
      await windowManager.setPreventClose(true);
      if (_isDesktop) {
        await _setupTray();
      }
    } catch (e) {
      AppLogger.warn('初始化窗口/托盘失败: $e');
    }
  }

  bool get _isDesktop => Platform.isWindows || Platform.isLinux;

  Future<void> _setupTray() async {
    try {
      await trayManager.setIcon('assets/icons/app_icon.ico');
      await trayManager.setToolTip('FRP 客户端');
      await trayManager.setContextMenu(
        Menu(items: [
          MenuItem(key: _menuItemShow, label: '显示主窗口'),
          MenuItem.separator(),
          MenuItem(key: _menuItemExit, label: '退出'),
        ]),
      );
    } catch (e) {
      AppLogger.warn('初始化托盘失败: $e');
    }
  }

  @override
  void onWindowClose() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final minimizeToTray =
        container.read(settingsProvider).value?.minimizeToTray ?? false;

    if (minimizeToTray && _isDesktop) {
      await windowManager.hide();
      return;
    }

    await _exitApp(container);
  }

  /// 退出前清理：断开连接、销毁托盘、关闭窗口
  Future<void> _exitApp(ProviderContainer container) async {
    try {
      final connectionState = container.read(connectionStateProvider);
      final state = connectionState.value;
      if (state == ProcessState.running ||
          state == ProcessState.starting) {
        final actions = container.read(connectionActionsProvider);
        await actions.disconnect();
      }
    } catch (e) {
      AppLogger.warn('退出前断开连接失败: $e');
    }

    try {
      if (_isDesktop) {
        await trayManager.destroy();
      }
    } catch (_) {}

    await windowManager.destroy();
  }

  // ---- 托盘交互 ----

  @override
  void onTrayIconMouseDown() {
    windowManager.show();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) async {
    switch (menuItem.key) {
      case _menuItemShow:
        await windowManager.show();
        await windowManager.focus();
      case _menuItemExit:
        final container = ProviderScope.containerOf(context, listen: false);
        await _exitApp(container);
    }
  }

  // ---- 应用生命周期 ----

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // detached 时窗口已在销毁，仅做兜底清理
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
