// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:io';
import 'package:frp_gui_client/core/utils/app_logger.dart';
import 'package:launch_at_startup/launch_at_startup.dart';

/// 开机自启管理器
///
/// 封装 launch_at_startup 包，仅在 Windows/Linux/macOS 桌面平台生效
class AutostartManager {
  AutostartManager._();

  static const String _appName = 'FRP客户端';

  /// 确保已配置（幂等，可重复调用）
  static void _ensureSetup() {
    LaunchAtStartup.instance.setup(
      appName: _appName,
      appPath: Platform.resolvedExecutable,
    );
  }

  /// 查询当前是否开机自启
  static Future<bool> isEnabled() async {
    if (!_isDesktop) return false;
    try {
      _ensureSetup();
      return await LaunchAtStartup.instance.isEnabled();
    } catch (e) {
      AppLogger.warn('查询开机自启状态失败: $e');
      return false;
    }
  }

  /// 启用开机自启
  static Future<bool> enable() async {
    if (!_isDesktop) return false;
    try {
      _ensureSetup();
      final ok = await LaunchAtStartup.instance.enable();
      AppLogger.info('启用开机自启: ${ok ? "成功" : "失败"}');
      return ok;
    } catch (e) {
      AppLogger.error('启用开机自启失败', e);
      return false;
    }
  }

  /// 禁用开机自启
  static Future<bool> disable() async {
    if (!_isDesktop) return false;
    try {
      _ensureSetup();
      final ok = await LaunchAtStartup.instance.disable();
      AppLogger.info('禁用开机自启: ${ok ? "成功" : "失败"}');
      return ok;
    } catch (e) {
      AppLogger.error('禁用开机自启失败', e);
      return false;
    }
  }

  static bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;
}
