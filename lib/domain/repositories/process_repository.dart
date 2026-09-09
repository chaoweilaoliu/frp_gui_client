// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';

/// FRP 进程管理仓储接口
abstract class ProcessRepository {
  /// 启动进程
  ///
  /// [config] FRP 配置
  /// 抛出异常如果启动失败
  Future<void> startProcess(FrpConfig config);

  /// 停止进程
  ///
  /// 抛出异常如果停止失败
  Future<void> stopProcess();

  /// 获取进程状态流
  ///
  /// 返回进程状态的实时流
  Stream<ProcessState> getProcessState();

  /// 获取进程输出流
  ///
  /// 返回进程标准输出和错误输出的实时流
  Stream<String> getProcessOutput();

  /// 检查进程是否正在运行
  bool get isRunning;
}
