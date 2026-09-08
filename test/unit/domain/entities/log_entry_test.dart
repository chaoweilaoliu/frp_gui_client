import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/domain/entities/log_entry.dart';

void main() {
  group('LogEntry.fromProcessOutput 日志级别解析', () {
    test('frpc 旧版 [I] 标记解析为 info', () {
      final entry = LogEntry.fromProcessOutput(
        '2026/09/08 10:00:00 [I] [proxy_manager.go:108] proxy added: [ssh]',
      );
      expect(entry.level, LogLevel.info);
    });

    test('frpc 旧版 [W] 标记解析为 warning', () {
      final entry = LogEntry.fromProcessOutput(
        '2026/09/08 10:00:00 [W] [control.go:170] reconnect to server error',
      );
      expect(entry.level, LogLevel.warning);
    });

    test('frpc 旧版 [E] 标记解析为 error', () {
      final entry = LogEntry.fromProcessOutput(
        '2026/09/08 10:00:00 [E] [root.go:119] connect to server failed',
      );
      expect(entry.level, LogLevel.error);
    });

    test('frpc 新版 [WARN] 标记解析为 warning', () {
      final entry = LogEntry.fromProcessOutput(
        '2026-09-08 10:00:00.123 [WARN] [client/control.go:170] retrying...',
      );
      expect(entry.level, LogLevel.warning);
    });

    test('frpc 新版 [ERROR] 标记解析为 error', () {
      final entry = LogEntry.fromProcessOutput(
        '2026-09-08 10:00:00.123 [ERROR] [client/root.go:119] dial tcp timeout',
      );
      expect(entry.level, LogLevel.error);
    });

    test('[STDERR] 前缀解析为 error', () {
      final entry = LogEntry.fromProcessOutput('[STDERR] panic: runtime error');
      expect(entry.level, LogLevel.error);
    });

    test('[SYSTEM] 前缀解析为 info', () {
      final entry = LogEntry.fromProcessOutput('[SYSTEM] FRP 客户端已启动');
      expect(entry.level, LogLevel.info);
    });
  });

  group('LogEntry.format', () {
    test('输出 [时间] [级别] 消息 格式', () {
      final entry = LogEntry(
        timestamp: DateTime(2026, 9, 8, 10, 30, 5),
        level: LogLevel.warning,
        message: 'hello',
      );
      expect(entry.format(), '[10:30:05] [WARN] hello');
    });
  });
}
