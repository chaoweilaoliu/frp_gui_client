// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/repositories/config_repository.dart';
import 'package:frp_gui_client/data/repositories/config_repository_impl.dart';
import 'package:frp_gui_client/data/datasources/local/hive_config_datasource.dart';

/// 配置数据源 Provider
final configDatasourceProvider = Provider<HiveConfigDatasource>((ref) {
  final datasource = HiveConfigDatasource();
  // 初始化将在应用启动时完成
  return datasource;
});

/// 配置仓储 Provider
final configRepositoryProvider = Provider<ConfigRepository>((ref) {
  final datasource = ref.watch(configDatasourceProvider);
  return ConfigRepositoryImpl(datasource);
});

/// 配置列表 Provider
final configListProvider = StreamProvider<List<FrpConfig>>((ref) {
  final repository = ref.watch(configRepositoryProvider);
  return repository.watchConfigs();
});

/// 激活配置 Provider
final activeConfigProvider = FutureProvider.autoDispose<FrpConfig?>((
  ref,
) async {
  final repository = ref.watch(configRepositoryProvider);

  try {
    return await repository.getActiveConfig().timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
  } catch (e) {
    return null;
  }
});

/// 配置操作 Provider
final configActionsProvider = Provider<ConfigActions>((ref) {
  final repository = ref.watch(configRepositoryProvider);
  return ConfigActions(repository, ref);
});

/// 配置操作类
class ConfigActions {
  final ConfigRepository _repository;
  final Ref _ref;

  ConfigActions(this._repository, this._ref);

  /// 添加配置
  Future<void> addConfig(FrpConfig config) async {
    try {
      await _repository.saveConfig(config);
      // 刷新列表
      _ref.invalidate(configListProvider);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('添加配置失败', cause: e);
    }
  }

  /// 更新配置
  Future<void> updateConfig(FrpConfig config) async {
    try {
      final updated = config.copyWith(updatedAt: DateTime.now());
      await _repository.saveConfig(updated);
      // 刷新列表
      _ref.invalidate(configListProvider);
      _ref.invalidate(activeConfigProvider);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('更新配置失败', cause: e);
    }
  }

  /// 删除配置
  Future<void> deleteConfig(String id) async {
    try {
      await _repository.deleteConfig(id);
      // 刷新列表
      _ref.invalidate(configListProvider);
      _ref.invalidate(activeConfigProvider);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('删除配置失败', cause: e);
    }
  }

  /// 设置激活配置
  Future<void> setActiveConfig(String id) async {
    try {
      await _repository.setActiveConfig(id);
      // 刷新激活配置
      _ref.invalidate(activeConfigProvider);
      _ref.invalidate(configListProvider);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('设置激活配置失败', cause: e);
    }
  }

  /// 获取配置详情
  Future<FrpConfig?> getConfig(String id) async {
    try {
      return await _repository.getConfigById(id);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('获取配置失败', cause: e);
    }
  }
}
