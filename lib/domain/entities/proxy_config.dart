// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:equatable/equatable.dart';

/// 代理类型枚举
enum ProxyType { tcp, udp, http, https, stcp, xtcp }

/// 代理配置实体
///
/// 表示单个代理的配置信息
class ProxyConfig extends Equatable {
  /// 代理名称（唯一标识）
  final String name;

  /// 代理类型
  final ProxyType type;

  /// 本地 IP 地址
  final String localIp;

  /// 本地端口
  final int localPort;

  /// 远程端口（服务器端口）
  final int? remotePort;

  /// 自定义域名（用于 http/https）
  final String? customDomain;

  /// 子域名（用于 http/https）
  final String? subdomain;

  /// 是否启用
  final bool enabled;

  const ProxyConfig({
    required this.name,
    required this.type,
    required this.localIp,
    required this.localPort,
    this.remotePort,
    this.customDomain,
    this.subdomain,
    this.enabled = true,
  });

  /// 创建新代理配置
  factory ProxyConfig.create({
    required String name,
    required ProxyType type,
    String? localIp,
    required int localPort,
    int? remotePort,
    String? customDomain,
    String? subdomain,
  }) {
    return ProxyConfig(
      name: name,
      type: type,
      localIp: localIp ?? '127.0.0.1',
      localPort: localPort,
      remotePort: remotePort,
      customDomain: customDomain,
      subdomain: subdomain,
    );
  }

  /// 复制并修改代理配置
  ProxyConfig copyWith({
    String? name,
    ProxyType? type,
    String? localIp,
    int? localPort,
    int? remotePort,
    String? customDomain,
    String? subdomain,
    bool? enabled,
  }) {
    return ProxyConfig(
      name: name ?? this.name,
      type: type ?? this.type,
      localIp: localIp ?? this.localIp,
      localPort: localPort ?? this.localPort,
      remotePort: remotePort ?? this.remotePort,
      customDomain: customDomain ?? this.customDomain,
      subdomain: subdomain ?? this.subdomain,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  List<Object?> get props => [
    name,
    type,
    localIp,
    localPort,
    remotePort,
    customDomain,
    subdomain,
    enabled,
  ];
}

/// ProxyType 扩展方法
extension ProxyTypeExtension on ProxyType {
  /// 转换为字符串
  String toShortString() {
    return toString().split('.').last;
  }
}

/// ProxyType 工具方法
class ProxyTypeHelper {
  /// 从字符串解析
  static ProxyType fromString(String value) {
    return ProxyType.values.firstWhere(
      (e) => e.toShortString() == value.toLowerCase(),
      orElse: () => ProxyType.tcp,
    );
  }
}
