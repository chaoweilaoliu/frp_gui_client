import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/data/repositories/log_repository_impl.dart';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/entities/log_entry.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';
import 'package:frp_gui_client/domain/repositories/process_repository.dart';

/// 可控的进程仓储假实现：手动推送输出行
class FakeProcessRepository implements ProcessRepository {
  final _outputController = StreamController<String>.broadcast();

  void emit(String line) => _outputController.add(line);

  @override
  Future<void> startProcess(FrpConfig config) async {}

  @override
  Future<void> stopProcess() async {}

  @override
  Stream<ProcessState> getProcessState() => const Stream.empty();

  @override
  Stream<String> getProcessOutput() => _outputController.stream;

  @override
  bool get isRunning => false;

  Future<void> close() => _outputController.close();
}

void main() {
  late FakeProcessRepository processRepo;

  setUp(() {
    processRepo = FakeProcessRepository();
  });

  tearDown(() async {
    await processRepo.close();
  });

  test('构造后立即订阅进程输出：界面未打开时日志也进入历史', () async {
    final repo = LogRepositoryImpl(processRepository: processRepo);

    processRepo.emit('[SYSTEM] 开始启动 frpc 进程...');
    processRepo.emit(
      '[STDOUT] 2026/09/08 10:00:00 [I] [root.go:139] login to server success',
    );

    await Future<void>.delayed(Duration.zero);

    final logs = await repo.getLogs();
    expect(logs.length, 3); // 初始系统日志 + 2 条输出
    expect(logs[1].message, contains('开始启动'));
    expect(logs[2].message, contains('login to server success'));

    await repo.dispose();
  });

  test('日志流只向订阅者推送订阅之后的新条目', () async {
    final repo = LogRepositoryImpl(processRepository: processRepo);
    final received = <LogEntry>[];
    final sub = repo.getLogStream().listen(received.add);

    processRepo.emit('[STDOUT] hello');
    await Future<void>.delayed(Duration.zero);

    expect(received.length, 1);
    expect(received.first.message, '[STDOUT] hello');

    await sub.cancel();
    await repo.dispose();
  });

  test('历史日志上限 1000 条，超出后丢弃最旧的', () async {
    final repo = LogRepositoryImpl(processRepository: processRepo);

    for (var i = 0; i < 1005; i++) {
      processRepo.emit('line-$i');
    }
    await Future<void>.delayed(Duration.zero);

    final logs = await repo.getLogs();
    // 总计 1 条初始日志 + 1005 条输出 = 1006，裁剪到 1000 后最旧保留 line-5
    expect(logs.length, 1000);
    expect(logs.first.message, 'line-5');
    expect(logs.last.message, 'line-1004');

    await repo.dispose();
  });

  test('clearLogs 清空历史', () async {
    final repo = LogRepositoryImpl(processRepository: processRepo);
    processRepo.emit('x');
    await Future<void>.delayed(Duration.zero);

    await repo.clearLogs();

    expect(await repo.getLogs(), isEmpty);
    await repo.dispose();
  });
}
