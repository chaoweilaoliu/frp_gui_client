// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:async';
import 'package:frp_gui_client/domain/entities/process_state.dart';

/// 自动重连服务：连接异常断开后按设置自动重试
///
/// 依赖全部通过构造注入（不依赖 Riverpod），便于单元测试。
///
/// 重试策略：
/// - 只在进程达到过 [ProcessState.running] 后异常退出（进入
///   [ProcessState.error]）时触发；从未连接成功的启动失败不重试，
///   避免配置错误时无限重启
/// - 用户手动断开（进入 stopping）会取消待执行的重试
/// - 指数退避：初始延迟起，每次翻倍，封顶值由构造参数 maxDelay 决定；
///   连接成功后归零
/// - 每次重试前重新读取设置开关，关闭自动重连立即生效
class AutoReconnectService {
  AutoReconnectService({
    required Stream<ProcessState> stateStream,
    required Future<bool> Function() isEnabled,
    required Future<void> Function() reconnect,
    required void Function(String message) systemLog,
    Duration initialDelay = const Duration(seconds: 5),
    Duration maxDelay = const Duration(seconds: 60),
  }) : _stateStream = stateStream,
       _isEnabled = isEnabled,
       _reconnect = reconnect,
       _systemLog = systemLog,
       _initialDelay = initialDelay,
       _maxDelay = maxDelay;

  final Stream<ProcessState> _stateStream;
  final Future<bool> Function() _isEnabled;
  final Future<void> Function() _reconnect;
  final void Function(String message) _systemLog;
  final Duration _initialDelay;
  final Duration _maxDelay;

  StreamSubscription<ProcessState>? _subscription;
  Timer? _retryTimer;

  bool _wasRunning = false;
  bool _userStopped = false;
  int _attempts = 0;

  /// 是否有待执行的重连
  bool get hasPendingRetry => _retryTimer?.isActive ?? false;

  /// 当前连续重试次数
  int get attempts => _attempts;

  /// 开始监听进程状态（由 Provider 创建时调用，重复调用无效果）
  void start() {
    if (_subscription != null) return;
    _subscription = _stateStream.listen(_onState);
  }

  void _onState(ProcessState state) {
    switch (state) {
      case ProcessState.running:
        _wasRunning = true;
        _userStopped = false;
        if (_attempts > 0) {
          _systemLog('自动重连成功（共重试 $_attempts 次）');
        }
        _attempts = 0;
      case ProcessState.stopping:
        // 用户主动断开：取消待执行的重试
        _userStopped = true;
        _cancelRetry();
      case ProcessState.stopped:
        if (_userStopped) {
          _wasRunning = false;
          _userStopped = false;
          _attempts = 0;
        }
      case ProcessState.starting:
        break;
      case ProcessState.error:
        if (_wasRunning && !_userStopped) {
          _scheduleRetry();
        }
    }
  }

  void _scheduleRetry() {
    _cancelRetry();

    final delay = _initialDelay * (1 << _attempts.clamp(0, 6));
    final wait = delay > _maxDelay ? _maxDelay : delay;
    _attempts++;

    _systemLog('连接异常断开，${wait.inSeconds} 秒后自动重连（第 $_attempts 次）');
    _retryTimer = Timer(wait, () async {
      // 重试前重新检查开关，设置页关闭自动重连可立即生效
      if (!await _isEnabled()) {
        _attempts = 0;
        return;
      }
      try {
        await _reconnect();
      } catch (_) {
        // 失败后状态流会再次进入 error 并安排下一次重试
      }
    });
  }

  void _cancelRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  /// 停止监听并取消重试计时器
  Future<void> dispose() async {
    _cancelRetry();
    await _subscription?.cancel();
    _subscription = null;
  }
}
