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

    // 解析日志级别
    LogLevel level = LogLevel.info;
    if (output.contains('[ERROR]') || output.toLowerCase().contains('error')) {
      level = LogLevel.error;
    } else if (output.contains('[WARN]') ||
        output.toLowerCase().contains('warn')) {
      level = LogLevel.warning;
    } else if (output.contains('[SYSTEM]')) {
      level = LogLevel.info;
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
