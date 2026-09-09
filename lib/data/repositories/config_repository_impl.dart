// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/repositories/config_repository.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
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
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('读取配置列表失败', cause: e);
    }
  }

  @override
  Future<FrpConfig?> getConfigById(String id) async {
    try {
      final model = await _datasource.getConfigById(id);
      return model?.toEntity();
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('读取配置失败', cause: e);
    }
  }

  @override
  Future<void> saveConfig(FrpConfig config) async {
    try {
      final model = FrpConfigModel.fromEntity(config);
      await _datasource.saveConfig(model);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('保存配置失败', cause: e);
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
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('删除配置失败', cause: e);
    }
  }

  @override
  Future<FrpConfig?> getActiveConfig() async {
    try {
      final activeId = await _datasource.getActiveConfigId();
      if (activeId == null) return null;

      return await getConfigById(activeId);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('读取激活配置失败', cause: e);
    }
  }

  @override
  Future<void> setActiveConfig(String id) async {
    try {
      // 验证配置存在
      final config = await getConfigById(id);
      if (config == null) {
        throw const ConfigException('配置不存在或已删除');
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
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('切换配置失败', cause: e);
    }
  }

  @override
  Stream<List<FrpConfig>> watchConfigs() {
    try {
      return _datasource.watchConfigs().map(
        (models) => models.map((m) => m.toEntity()).toList(),
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('监听配置变化失败', cause: e);
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _datasource.clearAll();
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('清除配置失败', cause: e);
    }
  }
}
