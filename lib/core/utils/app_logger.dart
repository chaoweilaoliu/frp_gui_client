// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/foundation.dart';

/// 应用内部日志工具
///
/// 统一代码库中的日志输出：debug/info/warn 仅在调试模式输出，
/// error 在所有模式输出（便于发布版排查问题）。
class AppLogger {
  AppLogger._();

  /// 调试细节日志（仅调试模式）
  static void debug(String message) => _log('DEBUG', message, debugOnly: true);

  /// 常规信息日志（仅调试模式）
  static void info(String message) => _log('INFO', message, debugOnly: true);

  /// 警告日志（仅调试模式）
  static void warn(String message) => _log('WARN', message, debugOnly: true);

  /// 错误日志（所有模式）
  static void error(String message, [Object? error, StackTrace? stack]) {
    final buffer = StringBuffer('[ERROR] $message');
    if (error != null) {
      buffer.write(' - $error');
    }
    if (stack != null) {
      buffer.write('\n$stack');
    }
    debugPrint(buffer.toString());
  }

  static void _log(String level, String message, {required bool debugOnly}) {
    if (debugOnly && !kDebugMode) return;
    debugPrint('[$level] $message');
  }
}
