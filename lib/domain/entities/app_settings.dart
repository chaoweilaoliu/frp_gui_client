// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:equatable/equatable.dart';

/// 应用设置实体
///
/// 主题模式由 theme provider 单独管理，此处只包含通用行为设置
class AppSettings extends Equatable {
  /// 连接断开后是否自动重连
  final bool autoReconnect;

  /// 是否开机自启动（仅 Windows 支持）
  final bool launchAtStartup;

  /// 关闭窗口时是否最小化到系统托盘而不是退出
  final bool minimizeToTray;

  const AppSettings({
    this.autoReconnect = false,
    this.launchAtStartup = false,
    this.minimizeToTray = false,
  });

  /// 默认设置
  static const AppSettings defaultSettings = AppSettings();

  /// 复制并修改
  AppSettings copyWith({
    bool? autoReconnect,
    bool? launchAtStartup,
    bool? minimizeToTray,
  }) {
    return AppSettings(
      autoReconnect: autoReconnect ?? this.autoReconnect,
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
    );
  }

  /// 序列化为 JSON（存入 Hive）
  Map<String, dynamic> toJson() => {
    'autoReconnect': autoReconnect,
    'launchAtStartup': launchAtStartup,
    'minimizeToTray': minimizeToTray,
  };

  /// 从 JSON 反序列化，缺失或类型错误的字段回退为默认值
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      autoReconnect: json['autoReconnect'] as bool? ?? false,
      launchAtStartup: json['launchAtStartup'] as bool? ?? false,
      minimizeToTray: json['minimizeToTray'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [autoReconnect, launchAtStartup, minimizeToTray];
}
