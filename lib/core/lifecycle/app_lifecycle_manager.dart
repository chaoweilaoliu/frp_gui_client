import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/presentation/providers/connection_provider.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';

/// 应用生命周期管理器
/// 
/// 处理应用关闭前的清理工作，如断开 FRP 连接
class AppLifecycleManager extends StatefulWidget {
  final Widget child;

  const AppLifecycleManager({
    super.key,
    required this.child,
  });

  @override
  State<AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends State<AppLifecycleManager>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      _handleAppClosing();
    }
  }

  /// 处理应用关闭
  void _handleAppClosing() async {
    try {
      // 获取 ProviderContainer
      final container = ProviderScope.containerOf(context, listen: false);
      
      // 检查连接状态
      final connectionState = container.read(connectionStateProvider);
      
      connectionState.whenData((state) async {
        if (state == ProcessState.running) {
          // 如果正在运行，先断开连接
          final actions = container.read(connectionActionsProvider);
          await actions.disconnect();
        }
      });
    } catch (e) {
      debugPrint('应用关闭清理失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
