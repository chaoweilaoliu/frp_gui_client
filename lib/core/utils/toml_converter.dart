import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/entities/proxy_config.dart';
import 'package:toml/toml.dart';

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

  /// 从 TOML 字符串解析为 FrpConfig
  ///
  /// [content] TOML 格式的配置内容（frpc 配置文件格式）
  /// [name] 配置名称，不提供时使用 "导入配置"
  /// 解析失败时抛出 FormatException
  static FrpConfig tomlToConfig(String content, {String? name}) {
    final Map<String, dynamic> data;
    try {
      data = TomlDocument.parse(content).toMap();
    } on FormatException catch (e) {
      throw FormatException('TOML 语法错误: ${e.message}', e.source, e.offset);
    } catch (e) {
      throw FormatException('TOML 语法错误: $e');
    }

    // 服务器配置
    final serverAddr = data['serverAddr'] as String? ?? '';
    final serverPort = data['serverPort'] as int? ?? 7000;
    if (serverAddr.isEmpty) {
      throw const FormatException('配置缺少服务器地址（serverAddr）');
    }

    // 认证信息
    String? authToken;
    final auth = data['auth'];
    if (auth is Map) {
      authToken = auth['token'] as String?;
    }

    // 代理列表
    final proxies = <ProxyConfig>[];
    final proxiesData = data['proxies'];
    if (proxiesData is List) {
      for (final proxyData in proxiesData) {
        if (proxyData is! Map) continue;

        final typeStr = proxyData['type'] as String? ?? 'tcp';
        // frpc 官方键为 localIP，同时兼容 localIp 写法
        final localIp =
            proxyData['localIP'] as String? ??
            proxyData['localIp'] as String? ??
            '127.0.0.1';

        // frpc 的 customDomains 是数组，取第一个作为自定义域名
        String? customDomain = proxyData['customDomain'] as String?;
        final customDomains = proxyData['customDomains'];
        if (customDomain == null && customDomains is List && customDomains.isNotEmpty) {
          customDomain = customDomains.first as String?;
        }

        proxies.add(
          ProxyConfig(
            name: proxyData['name'] as String? ?? 'proxy',
            type: ProxyTypeHelper.fromString(typeStr),
            localIp: localIp,
            localPort: proxyData['localPort'] as int? ?? 0,
            remotePort: proxyData['remotePort'] as int?,
            customDomain: customDomain,
            subdomain: proxyData['subdomain'] as String?,
          ),
        );
      }
    }

    return FrpConfig.create(
      name: name ?? '导入配置',
      serverAddr: serverAddr,
      serverPort: serverPort,
      authToken: authToken,
      proxies: proxies,
    );
  }
}
