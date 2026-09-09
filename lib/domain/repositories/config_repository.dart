// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:frp_gui_client/domain/entities/frp_config.dart';

/// 配置仓储接口
///
/// 定义配置数据的访问和管理操作
abstract class ConfigRepository {
  /// 获取所有配置
  Future<List<FrpConfig>> getAllConfigs();

  /// 根据 ID 获取配置
  Future<FrpConfig?> getConfigById(String id);

  /// 保存配置（新增或更新）
  Future<void> saveConfig(FrpConfig config);

  /// 删除配置
  Future<void> deleteConfig(String id);

  /// 获取当前激活的配置
  Future<FrpConfig?> getActiveConfig();

  /// 设置激活配置
  Future<void> setActiveConfig(String id);

  /// 监听配置变化
  Stream<List<FrpConfig>> watchConfigs();

  /// 清空所有配置（含激活状态）
  Future<void> clearAll();
}
