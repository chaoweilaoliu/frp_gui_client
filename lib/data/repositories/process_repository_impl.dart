// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:io';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';
import 'package:frp_gui_client/domain/repositories/process_repository.dart';
import 'package:frp_gui_client/data/datasources/process/windows_process_datasource.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/core/utils/frpc_binary_manager.dart';
import 'package:frp_gui_client/core/utils/app_logger.dart';
import 'package:frp_gui_client/core/utils/toml_converter.dart';

/// 进程仓储实现
class ProcessRepositoryImpl implements ProcessRepository {
  final WindowsProcessDatasource _datasource;
  final FrpcBinaryManager _binaryManager;

  ProcessRepositoryImpl({
    WindowsProcessDatasource? datasource,
    FrpcBinaryManager? binaryManager,
  }) : _datasource = datasource ?? WindowsProcessDatasource(),
       _binaryManager = binaryManager ?? FrpcBinaryManager();

  @override
  Future<void> startProcess(FrpConfig config) async {
    try {
      AppLogger.debug('startProcess() 开始，配置: ${config.name}');

      // 确保配置目录存在
      await _binaryManager.ensureConfigDirectory();

      // 生成 TOML 配置文件
      final tomlContent = TomlConverter.configToToml(config);

      // 验证配置
      final validationError = TomlConverter.validateToml(tomlContent);
      if (validationError != null) {
        throw ConfigException('配置验证失败', tip: validationError);
      }

      // 写入配置文件
      final configPath = await _binaryManager.getConfigPath();
      final configFile = File(configPath);
      await configFile.writeAsString(tomlContent);
      AppLogger.debug('配置文件已写入: $configPath（${tomlContent.length} 字符）');

      // 启动进程
      await _datasource.start(configPath);
      AppLogger.debug('datasource.start() 完成');
    } on AppException {
      rethrow;
    } catch (e, stack) {
      AppLogger.error('startProcess() 失败', e, stack);
      throw ConnectionException('启动 frpc 失败', cause: e);
    }
  }

  @override
  Future<void> stopProcess() async {
    try {
      await _datasource.stop();
    } on AppException {
      rethrow;
    } catch (e) {
      throw ConnectionException('停止 frpc 失败', cause: e);
    }
  }

  @override
  Stream<ProcessState> getProcessState() {
    return _datasource.stateStream;
  }

  @override
  Stream<String> getProcessOutput() {
    return _datasource.outputStream;
  }

  @override
  bool get isRunning => _datasource.isRunning;

  /// 释放资源
  Future<void> dispose() async {
    await _datasource.dispose();
  }
}
