// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

/// FRP 进程状态
enum ProcessState {
  /// 已停止
  stopped,

  /// 启动中
  starting,

  /// 运行中
  running,

  /// 停止中
  stopping,

  /// 错误
  error,
}

/// ProcessState 扩展
extension ProcessStateExtension on ProcessState {
  /// 是否可以启动
  bool get canStart =>
      this == ProcessState.stopped || this == ProcessState.error;

  /// 是否可以停止
  bool get canStop => this == ProcessState.running;

  /// 是否正在转换中
  bool get isTransitioning =>
      this == ProcessState.starting || this == ProcessState.stopping;

  /// 获取显示文本
  String get displayText {
    switch (this) {
      case ProcessState.stopped:
        return '已停止';
      case ProcessState.starting:
        return '启动中...';
      case ProcessState.running:
        return '运行中';
      case ProcessState.stopping:
        return '停止中...';
      case ProcessState.error:
        return '错误';
    }
  }
}
