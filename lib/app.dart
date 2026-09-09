// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/core/theme/app_theme.dart';
import 'package:frp_gui_client/core/router/app_router.dart';
import 'package:frp_gui_client/presentation/providers/theme_provider.dart';
import 'package:frp_gui_client/core/lifecycle/app_lifecycle_manager.dart';
import 'dart:async';

/// Root application widget
class FrpGuiApp extends ConsumerStatefulWidget {
  const FrpGuiApp({super.key});

  @override
  ConsumerState<FrpGuiApp> createState() => _FrpGuiAppState();
}

class _FrpGuiAppState extends ConsumerState<FrpGuiApp> {
  Timer? _themeCheckTimer;

  @override
  void initState() {
    super.initState();
    // 每小时检查一次主题（用于自动模式）
    _themeCheckTimer = Timer.periodic(
      const Duration(hours: 1),
      (_) => ref.read(appThemeModeProvider.notifier).checkAutoTheme(),
    );
  }

  @override
  void dispose() {
    _themeCheckTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return AppLifecycleManager(
      child: MaterialApp.router(
        title: 'FRP GUI Client',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        routerConfig: router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
