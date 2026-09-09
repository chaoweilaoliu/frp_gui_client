// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/app.dart';
import 'package:frp_gui_client/data/datasources/local/hive_config_datasource.dart';
import 'package:frp_gui_client/presentation/providers/config_provider.dart';
import 'package:frp_gui_client/presentation/providers/log_provider.dart';
import 'package:frp_gui_client/presentation/providers/reconnect_provider.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化窗口管理器
  await windowManager.ensureInitialized();

  // 设置窗口选项
  const windowOptions = WindowOptions(
    size: Size(800, 800),
    minimumSize: Size(600, 600),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    title: 'FRP 客户端',
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  try {
    // 初始化 Hive
    final datasource = HiveConfigDatasource();
    await datasource.init();

    final container = ProviderContainer(
      overrides: [
        // 提供已初始化的数据源实例
        configDatasourceProvider.overrideWithValue(datasource),
      ],
    );

    // 日志仓储、自动重连服务必须随应用启动创建：它们都是懒加载的，
    // 而 frpc 的输出流/状态流不缓存历史，晚创建会丢失事件
    // （日志永久丢失 / 断开后不触发重连）
    container.read(logRepositoryProvider);
    container.read(autoReconnectProvider);

    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const FrpGuiApp(),
      ),
    );
  } catch (e, stack) {
    debugPrint('应用初始化失败: $e\n$stack');
    // 初始化失败时显示错误
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text('应用初始化失败'),
                const SizedBox(height: 8),
                Text('错误: $e'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
