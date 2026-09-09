// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:equatable/equatable.dart';

/// 日志级别
enum LogLevel {
  /// 信息
  info,

  /// 警告
  warning,

  /// 错误
  error,
}

/// 日志级别扩展
extension LogLevelExtension on LogLevel {
  /// 获取显示文本
  String get displayText {
    switch (this) {
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARN';
      case LogLevel.error:
        return 'ERROR';
    }
  }
}

/// 日志条目
class LogEntry extends Equatable {
  /// 时间戳
  final DateTime timestamp;

  /// 日志级别
  final LogLevel level;

  /// 消息内容
  final String message;

  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
  });

  @override
  List<Object?> get props => [timestamp, level, message];

  /// 从进程输出解析日志条目
  factory LogEntry.fromProcessOutput(String output) {
    final now = DateTime.now();
    final lower = output.toLowerCase();

    // frpc 新版格式用 [INFO]/[WARN]/[ERROR]，旧版用 [I]/[W]/[E]；
    // 显式标记优先于关键字匹配（警告内容里常带 "error" 字样），
    // stderr 输出（崩溃/panic）一律视为错误
    LogLevel level = LogLevel.info;
    if (output.contains('[E]') ||
        output.contains('[ERROR]') ||
        output.contains('[STDERR]')) {
      level = LogLevel.error;
    } else if (output.contains('[W]') || output.contains('[WARN]')) {
      level = LogLevel.warning;
    } else if (lower.contains('error')) {
      level = LogLevel.error;
    } else if (lower.contains('warn')) {
      level = LogLevel.warning;
    }

    return LogEntry(timestamp: now, level: level, message: output);
  }

  /// 格式化为字符串
  String format() {
    final timeStr =
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
    return '[$timeStr] [${level.displayText}] $message';
  }
}
