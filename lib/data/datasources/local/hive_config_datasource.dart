// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:frp_gui_client/data/models/frp_config_model.dart';
import 'package:frp_gui_client/data/models/proxy_config_model.dart';
import 'package:frp_gui_client/domain/entities/proxy_config.dart';

/// Hive 配置数据源
///
/// 负责配置数据的本地持久化存储（使用 JSON 格式）
class HiveConfigDatasource {
  static const String _boxName = 'frp_configs';
  static const String _activeConfigKey = 'active_config_id';

  Box<String>? _box;

  /// 初始化 Hive
  ///
  /// [directory] 可选的存储目录；不提供时使用平台默认目录（测试中可传入临时目录）
  Future<void> init({String? directory}) async {
    if (directory != null) {
      Hive.init(directory);
    } else {
      await Hive.initFlutter();
    }

    // 打开 box（存储 JSON 字符串）
    _box = await Hive.openBox<String>(_boxName);

    // 首次启动时创建示例配置
    await _createDefaultConfigIfNeeded();
  }

  /// 创建默认示例配置
  Future<void> _createDefaultConfigIfNeeded() async {
    final configs = await getAllConfigs();
    if (configs.isEmpty) {
      const token = 'TokenTokenTokenToken';

      final defaultConfig = FrpConfigModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '示例服务器',
        serverAddr: '127.0.0.1',
        serverPort: 7000,
        authToken: token,
        proxies: const [
          ProxyConfigModel(
            name: 'ssh-tunnel',
            type: ProxyType.tcp,
            localIp: '127.0.0.1',
            localPort: 22,
            remotePort: 6000,
            enabled: true,
          ),
          ProxyConfigModel(
            name: 'web-service',
            type: ProxyType.http,
            localIp: '127.0.0.1',
            localPort: 8080,
            customDomain: 'example.com',
            enabled: false,
          ),
        ],
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await saveConfig(defaultConfig);
      await setActiveConfigId(defaultConfig.id);
    }
  }

  /// 确保已初始化
  Box<String> get _ensureBox {
    if (_box == null || !_box!.isOpen) {
      throw StateError('HiveConfigDatasource not initialized');
    }
    return _box!;
  }

  /// 获取所有配置
  Future<List<FrpConfigModel>> getAllConfigs() async {
    final box = _ensureBox;
    final configs = <FrpConfigModel>[];

    for (final key in box.keys) {
      if (key == _activeConfigKey) continue;

      final jsonStr = box.get(key);
      if (jsonStr != null) {
        try {
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          configs.add(FrpConfigModel.fromJson(json));
        } catch (e) {
          // 忽略损坏的数据
          continue;
        }
      }
    }

    return configs;
  }

  /// 根据 ID 获取配置
  Future<FrpConfigModel?> getConfigById(String id) async {
    final box = _ensureBox;
    final jsonStr = box.get(id);

    if (jsonStr == null) return null;

    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return FrpConfigModel.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// 保存配置
  Future<void> saveConfig(FrpConfigModel config) async {
    final box = _ensureBox;
    final jsonStr = jsonEncode(config.toJson());
    await box.put(config.id, jsonStr);
  }

  /// 删除配置
  Future<void> deleteConfig(String id) async {
    final box = _ensureBox;
    await box.delete(id);
  }

  /// 获取激活配置 ID
  Future<String?> getActiveConfigId() async {
    final box = _ensureBox;
    return box.get(_activeConfigKey);
  }

  /// 设置激活配置 ID
  Future<void> setActiveConfigId(String? id) async {
    final box = _ensureBox;
    if (id == null) {
      await box.delete(_activeConfigKey);
    } else {
      await box.put(_activeConfigKey, id);
    }
  }

  /// 监听配置变化
  Stream<List<FrpConfigModel>> watchConfigs() async* {
    final box = _ensureBox;

    // 立即发出当前配置列表
    yield await getAllConfigs();

    // 然后监听变化
    await for (final _ in box.watch()) {
      yield await getAllConfigs();
    }
  }

  /// 清空所有配置
  Future<void> clearAll() async {
    final box = _ensureBox;
    await box.clear();
  }

  /// 关闭数据源
  Future<void> close() async {
    await _box?.close();
    _box = null;
  }
}
