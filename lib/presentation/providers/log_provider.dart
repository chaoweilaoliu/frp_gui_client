// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/domain/entities/log_entry.dart';
import 'package:frp_gui_client/domain/repositories/log_repository.dart';
import 'package:frp_gui_client/data/repositories/log_repository_impl.dart';
import 'package:frp_gui_client/presentation/providers/connection_provider.dart';

/// 日志仓储 Provider
final logRepositoryProvider = Provider<LogRepository>((ref) {
  final processRepository = ref.watch(processRepositoryProvider);
  return LogRepositoryImpl(processRepository: processRepository);
});

/// 日志流 Provider
final logStreamProvider = StreamProvider<LogEntry>((ref) {
  final repository = ref.watch(logRepositoryProvider);
  return repository.getLogStream();
});

/// 历史日志 Provider
final historicalLogsProvider = FutureProvider<List<LogEntry>>((ref) {
  final repository = ref.watch(logRepositoryProvider);
  return repository.getLogs();
});

/// 日志级别过滤 Provider
final logLevelFilterProvider = StateProvider<Set<LogLevel>>((ref) {
  return {LogLevel.info, LogLevel.warning, LogLevel.error};
});

/// 日志搜索关键词 Provider
final logSearchQueryProvider = StateProvider<String>((ref) => '');

/// 日志操作 Provider
final logActionsProvider = Provider<LogActions>((ref) {
  final repository = ref.watch(logRepositoryProvider);
  return LogActions(repository);
});

/// 日志操作类
class LogActions {
  final LogRepository _repository;

  LogActions(this._repository);

  /// 清空日志
  Future<void> clearLogs() async {
    await _repository.clearLogs();
  }

  /// 导出日志
  Future<void> exportLogs(String filePath) async {
    await _repository.exportLogs(filePath);
  }
}
