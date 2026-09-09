import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/core/service/auto_reconnect_service.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';

void main() {
  late StreamController<ProcessState> states;
  late List<String> logs;
  late AutoReconnectService service;
  int reconnectCalls = 0;
  bool enabled = true;

  setUp(() {
    states = StreamController<ProcessState>.broadcast();
    logs = [];
    reconnectCalls = 0;
    enabled = true;
    service = AutoReconnectService(
      stateStream: states.stream,
      isEnabled: () async => enabled,
      reconnect: () async => reconnectCalls++,
      systemLog: logs.add,
      initialDelay: const Duration(milliseconds: 10),
      maxDelay: const Duration(milliseconds: 10),
    );
    service.start();
  });

  tearDown(() async {
    await service.dispose();
    await states.close();
  });

  Future<void> pump([int ms = 50]) => Future.delayed(Duration(milliseconds: ms));

  test('运行中异常断开后自动重连', () async {
    states.add(ProcessState.running);
    await pump(1);
    states.add(ProcessState.error);
    await pump();

    expect(reconnectCalls, 1);
    expect(logs.any((l) => l.contains('自动重连')), isTrue);
  });

  test('从未连接成功的启动失败不重连', () async {
    states.add(ProcessState.starting);
    await pump(1);
    states.add(ProcessState.error);
    await pump();

    expect(reconnectCalls, 0);
  });

  test('用户手动断开后不重连', () async {
    states.add(ProcessState.running);
    await pump(1);
    states.add(ProcessState.stopping);
    await pump(1);
    states.add(ProcessState.stopped);
    await pump();

    expect(reconnectCalls, 0);
  });

  test('等待重连期间用户手动断开，取消待执行的重试', () async {
    states.add(ProcessState.running);
    await pump(1);
    states.add(ProcessState.error); // 安排重连
    await pump(1);
    states.add(ProcessState.stopping); // 用户断开，应取消
    states.add(ProcessState.stopped);
    await pump();

    expect(reconnectCalls, 0);
    expect(service.hasPendingRetry, isFalse);
  });

  test('自动重连开关关闭时不重连', () async {
    enabled = false;
    states.add(ProcessState.running);
    await pump(1);
    states.add(ProcessState.error);
    await pump();

    expect(reconnectCalls, 0);
  });

  test('重连成功后重试计数归零并记录成功日志', () async {
    states.add(ProcessState.running);
    await pump(1);
    states.add(ProcessState.error);
    await pump(); // 触发重连

    expect(reconnectCalls, 1);
    expect(service.attempts, greaterThan(0));

    states.add(ProcessState.running);
    await pump(1);

    expect(service.attempts, 0);
    expect(logs.any((l) => l.contains('自动重连成功')), isTrue);
  });
}
