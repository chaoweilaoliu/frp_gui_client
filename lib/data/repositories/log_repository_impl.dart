// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:async';
import 'dart:io';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/domain/entities/log_entry.dart';
import 'package:frp_gui_client/domain/repositories/log_repository.dart';
import 'package:frp_gui_client/domain/repositories/process_repository.dart';

/// 日志仓储实现
class LogRepositoryImpl implements LogRepository {
  final ProcessRepository _processRepository;
  final List<LogEntry> _logs = [];
  final _logController = StreamController<LogEntry>.broadcast();
  StreamSubscription<String>? _outputSubscription;

  static const int _maxLogs = 1000;

  LogRepositoryImpl({required ProcessRepository processRepository})
    : _processRepository = processRepository {
    // 添加初始日志
    _addLog(
      LogEntry(
        timestamp: DateTime.now(),
        level: LogLevel.info,
        message: '[SYSTEM] 日志系统已就绪',
      ),
    );

    _startListening();
  }

  /// 开始监听进程输出
  void _startListening() {
    _outputSubscription = _processRepository.getProcessOutput().listen(
      (output) {
        final entry = LogEntry.fromProcessOutput(output);
        _addLog(entry);
      },
      onError: (error) {
        final entry = LogEntry(
          timestamp: DateTime.now(),
          level: LogLevel.error,
          message: '[SYSTEM] 日志监听错误: $error',
        );
        _addLog(entry);
      },
    );
  }

  /// 添加日志
  void _addLog(LogEntry entry) {
    _logs.add(entry);

    // 限制日志数量
    if (_logs.length > _maxLogs) {
      _logs.removeAt(0);
    }

    _logController.add(entry);
  }

  @override
  Stream<LogEntry> getLogStream() {
    return _logController.stream;
  }

  @override
  Future<List<LogEntry>> getLogs({int? limit}) async {
    if (limit == null || limit >= _logs.length) {
      return List.unmodifiable(_logs);
    }

    final startIndex = _logs.length - limit;
    return List.unmodifiable(_logs.sublist(startIndex));
  }

  @override
  Future<void> clearLogs() async {
    _logs.clear();
  }

  @override
  Future<void> exportLogs(String filePath) async {
    try {
      final file = File(filePath);
      final buffer = StringBuffer();

      for (final log in _logs) {
        buffer.writeln(log.format());
      }

      await file.writeAsString(buffer.toString());
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('导出日志失败', cause: e);
    }
  }

  @override
  void addSystem(String message) {
    _addLog(
      LogEntry(timestamp: DateTime.now(), level: LogLevel.info, message: message),
    );
  }

  /// 释放资源
  Future<void> dispose() async {
    await _outputSubscription?.cancel();
    await _logController.close();
  }
}
