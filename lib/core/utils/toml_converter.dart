import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/entities/proxy_config.dart';

/// TOML 配置文件转换工具
class TomlConverter {
  /// 将 FrpConfig 转换为 TOML 格式字符串
  ///
  /// [config] FRP 配置对象
  /// 返回 TOML 格式的配置字符串
  static String configToToml(FrpConfig config) {
    final buffer = StringBuffer();

    // 服务器配置（根级别，不使用 [common]）
    buffer.writeln('serverAddr = "${config.serverAddr}"');
    buffer.writeln('serverPort = ${config.serverPort}');

    final authToken = config.authToken;
    if (authToken != null && authToken.isNotEmpty) {
      buffer.writeln('auth.method = "token"');
      buffer.writeln('auth.token = "$authToken"');
    }

    buffer.writeln();

    // 代理配置
    for (final proxy in config.proxies) {
      if (!proxy.enabled) continue;

      buffer.writeln('[[proxies]]');
      buffer.writeln('name = "${proxy.name}"');
      buffer.writeln('type = "${proxy.type.name}"');
      buffer.writeln('localIP = "${proxy.localIp}"');
      buffer.writeln('localPort = ${proxy.localPort}');

      final remotePort = proxy.remotePort;
      if (remotePort != null && remotePort > 0) {
        buffer.writeln('remotePort = $remotePort');
      }

      final customDomain = proxy.customDomain;
      if (customDomain != null && customDomain.isNotEmpty) {
        buffer.writeln('customDomains = ["$customDomain"]');
      }

      final subdomain = proxy.subdomain;
      if (subdomain != null && subdomain.isNotEmpty) {
        buffer.writeln('subdomain = "$subdomain"');
      }

      buffer.writeln();
    }

    return buffer.toString();
  }

  /// 验证 TOML 配置字符串
  ///
  /// [tomlString] TOML 格式的配置字符串
  /// 返回验证结果，如果有错误返回错误信息
  static String? validateToml(String tomlString) {
    if (tomlString.trim().isEmpty) {
      return '配置内容不能为空';
    }

    // 基本验证：检查是否包含必要的配置项
    if (!tomlString.contains('serverAddr')) {
      return '配置缺少服务器地址';
    }

    return null;
  }
}
