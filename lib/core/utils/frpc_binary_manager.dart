// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// FRP 客户端二进制文件管理器
class FrpcBinaryManager {
  static const String _frpcFileName = 'frpc.exe';
  static const String _configFileName = 'frpc.toml';

  /// 获取 frpc 可执行文件路径
  Future<String> getFrpcPath() async {
    // 1. 开发模式：检查项目根目录
    final currentDir = Directory.current.path;
    final projectFrpc = File(
      path.join(currentDir, 'assets', 'frpc', 'windows', 'frpc.exe'),
    );
    if (projectFrpc.existsSync()) {
      return projectFrpc.absolute.path;
    }

    // 2. 发布模式：检查可执行文件所在目录的 data/flutter_assets
    final exePath = Platform.resolvedExecutable;
    final exeDir = path.dirname(exePath);
    final bundledFrpc = File(
      path.join(
        exeDir,
        'data',
        'flutter_assets',
        'assets',
        'frpc',
        'windows',
        'frpc.exe',
      ),
    );
    if (bundledFrpc.existsSync()) {
      return bundledFrpc.absolute.path;
    }

    // 3. 备用：检查可执行文件同级目录
    final sameDirFrpc = File(path.join(exeDir, 'frpc.exe'));
    if (sameDirFrpc.existsSync()) {
      return sameDirFrpc.absolute.path;
    }

    // 4. 使用应用数据目录
    final appDir = await getApplicationSupportDirectory();
    final frpcPath = path.join(appDir.path, 'bin', _frpcFileName);
    return frpcPath;
  }

  /// 获取配置文件路径
  Future<String> getConfigPath() async {
    final appDir = await getApplicationSupportDirectory();
    final configPath = path.join(appDir.path, 'config', _configFileName);
    return configPath;
  }

  /// 检查 frpc 是否存在
  Future<bool> checkFrpcExists() async {
    try {
      final frpcPath = await getFrpcPath();
      final file = File(frpcPath);
      return file.existsSync();
    } catch (e) {
      return false;
    }
  }

  /// 从 assets 复制 frpc 到应用目录
  Future<void> _copyFrpcFromAssets() async {
    try {
      final appDir = await getApplicationSupportDirectory();
      final frpcPath = path.join(appDir.path, 'bin', _frpcFileName);
      final binDir = Directory(path.dirname(frpcPath));

      // 创建目录
      if (!binDir.existsSync()) {
        await binDir.create(recursive: true);
      }

      // 尝试从 assets 复制
      try {
        final data = await rootBundle.load('assets/frpc/windows/frpc.exe');
        final bytes = data.buffer.asUint8List();
        await File(frpcPath).writeAsBytes(bytes);
      } catch (e) {
        // assets 不可用，尝试从项目目录复制
        final projectFrpc = File('assets/frpc/windows/frpc.exe');
        if (projectFrpc.existsSync()) {
          await projectFrpc.copy(frpcPath);
        } else {
          throw Exception('找不到 frpc.exe 文件');
        }
      }
    } catch (e) {
      throw Exception('复制 frpc 失败: $e');
    }
  }

  /// 获取 frpc 版本
  Future<String?> getFrpcVersion() async {
    try {
      final frpcPath = await getFrpcPath();
      final result = await Process.run(frpcPath, ['--version']);

      if (result.exitCode == 0) {
        final output = result.stdout.toString().trim();
        final versionMatch = RegExp(r'(\d+\.\d+\.\d+)').firstMatch(output);
        return versionMatch?.group(1);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 确保 frpc 二进制文件存在
  Future<void> ensureFrpcExists() async {
    final exists = await checkFrpcExists();
    if (!exists) {
      // 尝试从 assets 部署 frpc 到应用数据目录
      await _copyFrpcFromAssets();
      final deployed = await checkFrpcExists();
      if (!deployed) {
        final frpcPath = await getFrpcPath();
        throw Exception(
          '未找到 frpc 可执行文件。\n'
          '请确保 frpc.exe 位于: ${path.dirname(frpcPath)}',
        );
      }
    }
  }

  /// 创建配置文件目录
  Future<void> ensureConfigDirectory() async {
    final configPath = await getConfigPath();
    final configDir = Directory(path.dirname(configPath));

    if (!configDir.existsSync()) {
      await configDir.create(recursive: true);
    }
  }
}
