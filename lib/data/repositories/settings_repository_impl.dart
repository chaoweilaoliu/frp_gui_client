// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:frp_gui_client/domain/entities/app_settings.dart';
import 'package:frp_gui_client/domain/repositories/settings_repository.dart';

/// 应用设置仓储实现
///
/// 使用 Hive 'settings' box 的 'app_settings' 键存储 JSON。
/// 与主题设置（theme_mode 键）共用同一个 box。
class SettingsRepositoryImpl implements SettingsRepository {
  static const String _boxName = 'settings';
  static const String _settingsKey = 'app_settings';

  /// 打开（或复用已打开的）settings box
  Future<Box<String>> _openBox() => Hive.openBox<String>(_boxName);

  @override
  Future<AppSettings> getSettings() async {
    try {
      final box = await _openBox();
      final jsonStr = box.get(_settingsKey);
      if (jsonStr == null) {
        return AppSettings.defaultSettings;
      }
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return AppSettings.fromJson(json);
    } catch (_) {
      // 数据损坏时回退默认值
      return AppSettings.defaultSettings;
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final box = await _openBox();
    await box.put(_settingsKey, jsonEncode(settings.toJson()));
  }
}
