// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:frp_gui_client/domain/entities/proxy_config.dart';

/// 代理配置数据模型
///
/// 用于持久化存储
class ProxyConfigModel extends ProxyConfig {
  const ProxyConfigModel({
    required super.name,
    required super.type,
    required super.localIp,
    required super.localPort,
    super.remotePort,
    super.customDomain,
    super.subdomain,
    required super.enabled,
  });

  /// 从实体创建模型
  factory ProxyConfigModel.fromEntity(ProxyConfig entity) {
    return ProxyConfigModel(
      name: entity.name,
      type: entity.type,
      localIp: entity.localIp,
      localPort: entity.localPort,
      remotePort: entity.remotePort,
      customDomain: entity.customDomain,
      subdomain: entity.subdomain,
      enabled: entity.enabled,
    );
  }

  /// 转换为实体
  ProxyConfig toEntity() {
    return ProxyConfig(
      name: name,
      type: type,
      localIp: localIp,
      localPort: localPort,
      remotePort: remotePort,
      customDomain: customDomain,
      subdomain: subdomain,
      enabled: enabled,
    );
  }

  /// 从 JSON 创建
  factory ProxyConfigModel.fromJson(Map<String, dynamic> json) {
    return ProxyConfigModel(
      name: json['name'] as String,
      type: ProxyTypeHelper.fromString(json['type'] as String),
      localIp: json['localIp'] as String,
      localPort: json['localPort'] as int,
      remotePort: json['remotePort'] as int?,
      customDomain: json['customDomain'] as String?,
      subdomain: json['subdomain'] as String?,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type.toShortString(),
      'localIp': localIp,
      'localPort': localPort,
      'remotePort': remotePort,
      'customDomain': customDomain,
      'subdomain': subdomain,
      'enabled': enabled,
    };
  }
}
