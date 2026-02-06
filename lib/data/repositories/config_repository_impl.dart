import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/repositories/config_repository.dart';
import 'package:frp_gui_client/data/datasources/local/hive_config_datasource.dart';
import 'package:frp_gui_client/data/models/frp_config_model.dart';

/// 配置仓储实现
///
/// 使用 Hive 进行本地持久化存储
class ConfigRepositoryImpl implements ConfigRepository {
  final HiveConfigDatasource _datasource;

  ConfigRepositoryImpl(this._datasource);

  @override
  Future<List<FrpConfig>> getAllConfigs() async {
    try {
      final models = await _datasource.getAllConfigs();
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to get all configs: $e');
    }
  }

  @override
  Future<FrpConfig?> getConfigById(String id) async {
    try {
      final model = await _datasource.getConfigById(id);
      return model?.toEntity();
    } catch (e) {
      throw Exception('Failed to get config by id: $e');
    }
  }

  @override
  Future<void> saveConfig(FrpConfig config) async {
    try {
      final model = FrpConfigModel.fromEntity(config);
      await _datasource.saveConfig(model);
    } catch (e) {
      throw Exception('Failed to save config: $e');
    }
  }

  @override
  Future<void> deleteConfig(String id) async {
    try {
      // 如果删除的是激活配置，先取消激活
      final activeConfig = await getActiveConfig();
      if (activeConfig?.id == id) {
        await _datasource.setActiveConfigId(null);
      }

      await _datasource.deleteConfig(id);
    } catch (e) {
      throw Exception('Failed to delete config: $e');
    }
  }

  @override
  Future<FrpConfig?> getActiveConfig() async {
    try {
      final activeId = await _datasource.getActiveConfigId();
      if (activeId == null) return null;

      return await getConfigById(activeId);
    } catch (e) {
      throw Exception('Failed to get active config: $e');
    }
  }

  @override
  Future<void> setActiveConfig(String id) async {
    try {
      // 验证配置存在
      final config = await getConfigById(id);
      if (config == null) {
        throw Exception('Config not found: $id');
      }

      // 取消之前的激活配置
      final allConfigs = await getAllConfigs();
      for (final cfg in allConfigs) {
        if (cfg.isActive) {
          final updated = cfg.copyWith(isActive: false);
          await saveConfig(updated);
        }
      }

      // 设置新的激活配置
      final updated = config.copyWith(isActive: true);
      await saveConfig(updated);
      await _datasource.setActiveConfigId(id);
    } catch (e) {
      throw Exception('Failed to set active config: $e');
    }
  }

  @override
  Stream<List<FrpConfig>> watchConfigs() {
    try {
      return _datasource.watchConfigs().map(
        (models) => models.map((m) => m.toEntity()).toList(),
      );
    } catch (e) {
      throw Exception('Failed to watch configs: $e');
    }
  }
}
