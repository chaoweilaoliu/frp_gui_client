import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/core/utils/toml_converter.dart';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/entities/proxy_config.dart';

void main() {
  group('TomlConverter.configToToml', () {
    test('应生成包含服务器信息的 TOML', () {
      final config = FrpConfig.create(
        name: '测试',
        serverAddr: '192.168.1.1',
        serverPort: 7000,
        authToken: 'mytoken',
        proxies: const [],
      );

      final toml = TomlConverter.configToToml(config);

      expect(toml, contains('serverAddr = "192.168.1.1"'));
      expect(toml, contains('serverPort = 7000'));
      expect(toml, contains('auth.method = "token"'));
      expect(toml, contains('auth.token = "mytoken"'));
    });

    test('应跳过禁用的代理', () {
      final config = FrpConfig.create(
        name: '测试',
        serverAddr: '1.2.3.4',
        serverPort: 7000,
        proxies: const [
          ProxyConfig(name: 'a', type: ProxyType.tcp, localIp: '127.0.0.1', localPort: 22, remotePort: 6000),
          ProxyConfig(name: 'b', type: ProxyType.tcp, localIp: '127.0.0.1', localPort: 80, remotePort: 8080, enabled: false),
        ],
      );

      final toml = TomlConverter.configToToml(config);

      expect(toml, contains('name = "a"'));
      expect(toml, isNot(contains('name = "b"')));
    });

    test('自定义域名应导出为 customDomains 数组', () {
      final config = FrpConfig.create(
        name: '测试',
        serverAddr: '1.2.3.4',
        serverPort: 7000,
        proxies: const [
          ProxyConfig(name: 'web', type: ProxyType.http, localIp: '127.0.0.1', localPort: 8080, customDomain: 'example.com'),
        ],
      );

      final toml = TomlConverter.configToToml(config);

      expect(toml, contains('customDomains = ["example.com"]'));
    });
  });

  group('TomlConverter.validateToml', () {
    test('空内容应返回错误', () {
      expect(TomlConverter.validateToml('  \n '), isNotNull);
    });

    test('缺少 serverAddr 应返回错误', () {
      expect(TomlConverter.validateToml('serverPort = 7000'), isNotNull);
    });

    test('有效配置应返回 null', () {
      expect(
        TomlConverter.validateToml('serverAddr = "1.2.3.4"\nserverPort = 7000'),
        isNull,
      );
    });
  });

  group('TomlConverter.tomlToConfig', () {
    test('应解析标准 frpc 配置', () {
      const content = '''
serverAddr = "example.com"
serverPort = 7500

[auth]
method = "token"
token = "secret"

[[proxies]]
name = "ssh"
type = "tcp"
localIP = "127.0.0.1"
localPort = 22
remotePort = 6000

[[proxies]]
name = "web"
type = "http"
localIP = "10.0.0.1"
localPort = 8080
customDomains = ["a.com", "b.com"]
subdomain = "myapp"
''';

      final config = TomlConverter.tomlToConfig(content, name: '导入的名字');

      expect(config.name, '导入的名字');
      expect(config.serverAddr, 'example.com');
      expect(config.serverPort, 7500);
      expect(config.authToken, 'secret');
      expect(config.proxies.length, 2);

      final ssh = config.proxies[0];
      expect(ssh.name, 'ssh');
      expect(ssh.type, ProxyType.tcp);
      expect(ssh.localIp, '127.0.0.1');
      expect(ssh.localPort, 22);
      expect(ssh.remotePort, 6000);
      expect(ssh.enabled, isTrue);

      final web = config.proxies[1];
      expect(web.type, ProxyType.http);
      expect(web.customDomain, 'a.com');
      expect(web.subdomain, 'myapp');
      expect(web.remotePort, isNull);
    });

    test('缺失字段应使用默认值', () {
      const content = '''
serverAddr = "1.2.3.4"

[[proxies]]
name = "p"
''';

      final config = TomlConverter.tomlToConfig(content);

      expect(config.serverPort, 7000);
      expect(config.authToken, isNull);
      expect(config.proxies.single.type, ProxyType.tcp);
      expect(config.proxies.single.localIp, '127.0.0.1');
      expect(config.proxies.single.localPort, 0);
    });

    test('缺少 serverAddr 应抛出 FormatException', () {
      expect(
        () => TomlConverter.tomlToConfig('serverPort = 7000'),
        throwsFormatException,
      );
    });

    test('语法错误应抛出 FormatException', () {
      expect(
        () => TomlConverter.tomlToConfig('this is not [valid toml'),
        throwsFormatException,
      );
    });

    test('与 configToToml 往返转换应保留字段', () {
      final original = FrpConfig.create(
        name: '往返',
        serverAddr: 'round.trip.example',
        serverPort: 7100,
        authToken: 'rt-token',
        proxies: const [
          ProxyConfig(
            name: 'ssh-tunnel',
            type: ProxyType.tcp,
            localIp: '127.0.0.1',
            localPort: 22,
            remotePort: 6022,
          ),
          ProxyConfig(
            name: 'web',
            type: ProxyType.https,
            localIp: '192.168.0.5',
            localPort: 443,
            customDomain: 'rt.example.com',
            subdomain: 'rt',
          ),
        ],
      );

      final toml = TomlConverter.configToToml(original);
      final parsed = TomlConverter.tomlToConfig(toml, name: original.name);

      expect(parsed.serverAddr, original.serverAddr);
      expect(parsed.serverPort, original.serverPort);
      expect(parsed.authToken, original.authToken);
      expect(parsed.proxies.length, 2);

      final parsedSsh = parsed.proxies[0];
      expect(parsedSsh.name, 'ssh-tunnel');
      expect(parsedSsh.type, ProxyType.tcp);
      expect(parsedSsh.localIp, '127.0.0.1');
      expect(parsedSsh.localPort, 22);
      expect(parsedSsh.remotePort, 6022);

      final parsedWeb = parsed.proxies[1];
      expect(parsedWeb.type, ProxyType.https);
      expect(parsedWeb.customDomain, 'rt.example.com');
      expect(parsedWeb.subdomain, 'rt');
    });
  });
}
