// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:equatable/equatable.dart';
import 'package:frp_gui_client/domain/entities/proxy_config.dart';

/// FRP 配置实体
///
/// 表示一个完整的 FRP 客户端配置，包括服务器信息和代理列表
class FrpConfig extends Equatable {
  /// 配置唯一标识符
  final String id;

  /// 配置名称
  final String name;

  /// 服务器地址
  final String serverAddr;

  /// 服务器端口
  final int serverPort;

  /// 认证 Token（可选）
  final String? authToken;

  /// 用户名（可选）
  final String? user;

  /// 代理配置列表
  final List<ProxyConfig> proxies;

  /// 是否为当前激活配置
  final bool isActive;

  /// 创建时间
  final DateTime createdAt;

  /// 最后修改时间
  final DateTime updatedAt;

  const FrpConfig({
    required this.id,
    required this.name,
    required this.serverAddr,
    required this.serverPort,
    this.authToken,
    this.user,
    required this.proxies,
    this.isActive = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 创建新配置
  factory FrpConfig.create({
    required String name,
    required String serverAddr,
    required int serverPort,
    String? authToken,
    String? user,
    List<ProxyConfig>? proxies,
  }) {
    final now = DateTime.now();
    return FrpConfig(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      serverAddr: serverAddr,
      serverPort: serverPort,
      authToken: authToken,
      user: user,
      proxies: proxies ?? [],
      createdAt: now,
      updatedAt: now,
    );
  }

  /// 复制并修改配置
  FrpConfig copyWith({
    String? id,
    String? name,
    String? serverAddr,
    int? serverPort,
    String? authToken,
    String? user,
    List<ProxyConfig>? proxies,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FrpConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      serverAddr: serverAddr ?? this.serverAddr,
      serverPort: serverPort ?? this.serverPort,
      authToken: authToken ?? this.authToken,
      user: user ?? this.user,
      proxies: proxies ?? this.proxies,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    serverAddr,
    serverPort,
    authToken,
    user,
    proxies,
    isActive,
    createdAt,
    updatedAt,
  ];
}
