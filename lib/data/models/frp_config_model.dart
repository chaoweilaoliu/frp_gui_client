// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/data/models/proxy_config_model.dart';

/// FRP 配置数据模型
///
/// 用于持久化存储
class FrpConfigModel extends FrpConfig {
  const FrpConfigModel({
    required super.id,
    required super.name,
    required super.serverAddr,
    required super.serverPort,
    super.authToken,
    super.user,
    required super.proxies,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  /// 从实体创建模型
  factory FrpConfigModel.fromEntity(FrpConfig entity) {
    return FrpConfigModel(
      id: entity.id,
      name: entity.name,
      serverAddr: entity.serverAddr,
      serverPort: entity.serverPort,
      authToken: entity.authToken,
      user: entity.user,
      proxies: entity.proxies
          .map((p) => ProxyConfigModel.fromEntity(p))
          .toList(),
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// 转换为实体
  FrpConfig toEntity() {
    return FrpConfig(
      id: id,
      name: name,
      serverAddr: serverAddr,
      serverPort: serverPort,
      authToken: authToken,
      user: user,
      proxies: proxies,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// 从 JSON 创建
  factory FrpConfigModel.fromJson(Map<String, dynamic> json) {
    return FrpConfigModel(
      id: json['id'] as String,
      name: json['name'] as String,
      serverAddr: json['serverAddr'] as String,
      serverPort: json['serverPort'] as int,
      authToken: json['authToken'] as String?,
      user: json['user'] as String?,
      proxies: (json['proxies'] as List<dynamic>)
          .map((e) => ProxyConfigModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      isActive: json['isActive'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'serverAddr': serverAddr,
      'serverPort': serverPort,
      'authToken': authToken,
      'user': user,
      'proxies': proxies.map((p) => (p as ProxyConfigModel).toJson()).toList(),
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
