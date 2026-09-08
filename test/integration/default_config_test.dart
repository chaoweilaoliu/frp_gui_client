import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/data/datasources/local/hive_config_datasource.dart';
import 'package:frp_gui_client/domain/entities/proxy_config.dart';

/// 测试默认配置生成
void main() {
  late HiveConfigDatasource datasource;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('frp_hive_test');
    datasource = HiveConfigDatasource();
    await datasource.init(directory: tempDir.path);
  });

  tearDown(() async {
    await datasource.clearAll();
    await datasource.close();
    await tempDir.delete(recursive: true);
  });

  test('首次启动应自动创建默认配置', () async {
    // 获取所有配置
    final configs = await datasource.getAllConfigs();

    // 验证配置已创建
    expect(configs.length, 1);

    final config = configs.first;
    expect(config.name, '示例服务器');
    expect(config.serverAddr, '127.0.0.1');
    expect(config.serverPort, 7000);
    expect(config.authToken, 'TokenTokenTokenToken');
    expect(config.isActive, true);

    // 验证代理配置
    expect(config.proxies.length, 2);

    final sshProxy = config.proxies.firstWhere((p) => p.name == 'ssh-tunnel');
    expect(sshProxy.type, ProxyType.tcp);
    expect(sshProxy.localIp, '127.0.0.1');
    expect(sshProxy.localPort, 22);
    expect(sshProxy.remotePort, 6000);
    expect(sshProxy.enabled, true);

    final webProxy = config.proxies.firstWhere((p) => p.name == 'web-service');
    expect(webProxy.type, ProxyType.http);
    expect(webProxy.localIp, '127.0.0.1');
    expect(webProxy.localPort, 8080);
    expect(webProxy.customDomain, 'example.com');
    expect(webProxy.enabled, false);
  });

  test('默认配置应被设置为激活状态', () async {
    final activeId = await datasource.getActiveConfigId();
    expect(activeId, isNotNull);

    final activeConfig = await datasource.getConfigById(activeId!);
    expect(activeConfig, isNotNull);
    expect(activeConfig!.name, '示例服务器');
  });
}
