// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/core/service/auto_reconnect_service.dart';
import 'package:frp_gui_client/presentation/providers/connection_provider.dart';
import 'package:frp_gui_client/presentation/providers/log_provider.dart';
import 'package:frp_gui_client/presentation/providers/settings_provider.dart';

/// 自动重连服务 Provider
///
/// 与日志仓储一样必须随应用启动创建（在 main.dart 预热），
/// 否则退出事件发生时无人监听，重连不会触发。
final autoReconnectProvider = Provider<AutoReconnectService>((ref) {
  final processRepository = ref.watch(processRepositoryProvider);
  final logRepository = ref.watch(logRepositoryProvider);

  final service = AutoReconnectService(
    stateStream: processRepository.getProcessState(),
    isEnabled: () async =>
        ref.read(settingsProvider).valueOrNull?.autoReconnect ?? false,
    reconnect: () => ref.read(connectionActionsProvider).connect(),
    systemLog: logRepository.addSystem,
  );

  ref.onDispose(service.dispose);
  service.start();

  return service;
});
