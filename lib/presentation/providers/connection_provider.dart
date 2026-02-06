import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';
import 'package:frp_gui_client/domain/repositories/process_repository.dart';
import 'package:frp_gui_client/data/repositories/process_repository_impl.dart';
import 'package:frp_gui_client/presentation/providers/config_provider.dart';

/// 进程仓储单例
final _processRepositoryInstance = ProcessRepositoryImpl();

/// 进程仓储 Provider
final processRepositoryProvider = Provider<ProcessRepository>((ref) {
  return _processRepositoryInstance;
});

/// 连接状态 Provider
final connectionStateProvider = StreamProvider<ProcessState>((ref) async* {
  final repository = ref.watch(processRepositoryProvider);
  
  // 立即发出初始状态
  yield ProcessState.stopped;
  
  // 然后监听状态变化
  await for (final state in repository.getProcessState()) {
    yield state;
  }
});

/// 进程输出 Provider
final processOutputProvider = StreamProvider<String>((ref) async* {
  final repository = ref.watch(processRepositoryProvider);
  
  // 立即发出欢迎消息
  yield '[SYSTEM] 日志系统已就绪';
  
  // 然后监听进程输出
  await for (final output in repository.getProcessOutput()) {
    yield output;
  }
});

/// 连接操作 Provider
final connectionActionsProvider = Provider<ConnectionActions>((ref) {
  final repository = ref.watch(processRepositoryProvider);
  return ConnectionActions(repository, ref);
});

/// 连接操作类
class ConnectionActions {
  final ProcessRepository _repository;
  final Ref _ref;

  ConnectionActions(this._repository, this._ref);

  /// 连接
  Future<void> connect() async {
    // 防止重复点击
    if (_repository.isRunning) {
      throw Exception('进程已在运行中');
    }
    
    try {
      print('[DEBUG] ConnectionActions.connect() 开始');
      
      // 检查是否有激活配置
      final activeConfig = await _ref.read(activeConfigProvider.future);
      print('[DEBUG] 激活配置: ${activeConfig?.name ?? "null"}');
      
      if (activeConfig == null) {
        throw Exception('请先选择一个配置');
      }

      // 启动进程
      print('[DEBUG] 调用 startProcess...');
      await _repository.startProcess(activeConfig);
      print('[DEBUG] startProcess 完成');
    } catch (e, stack) {
      print('[DEBUG] ConnectionActions.connect() 异常: $e');
      print('[DEBUG] 堆栈: $stack');
      rethrow;
    }
  }

  /// 断开
  Future<void> disconnect() async {
    await _repository.stopProcess();
  }

  /// 检查是否正在运行
  bool get isRunning => _repository.isRunning;
}
