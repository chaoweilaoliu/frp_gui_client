// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:frp_gui_client/domain/entities/app_settings.dart';

/// 应用设置仓储接口
abstract class SettingsRepository {
  /// 读取设置（存储不存在时返回默认值）
  Future<AppSettings> getSettings();

  /// 保存设置
  Future<void> saveSettings(AppSettings settings);
}
