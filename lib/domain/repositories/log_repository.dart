// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:frp_gui_client/domain/entities/log_entry.dart';

/// 日志仓储接口
abstract class LogRepository {
  /// 获取日志流
  ///
  /// 返回实时日志流
  Stream<LogEntry> getLogStream();

  /// 获取历史日志
  ///
  /// [limit] 限制返回的日志数量
  /// 返回日志列表
  Future<List<LogEntry>> getLogs({int? limit});

  /// 清空日志
  Future<void> clearLogs();

  /// 导出日志到文件
  ///
  /// [filePath] 导出文件路径
  Future<void> exportLogs(String filePath);

  /// 添加一条系统日志（应用自身的运行信息，如自动重连）
  void addSystem(String message);
}
