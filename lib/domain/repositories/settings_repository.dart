import 'package:frp_gui_client/domain/entities/app_settings.dart';

/// 应用设置仓储接口
abstract class SettingsRepository {
  /// 读取设置（存储不存在时返回默认值）
  Future<AppSettings> getSettings();

  /// 保存设置
  Future<void> saveSettings(AppSettings settings);
}
