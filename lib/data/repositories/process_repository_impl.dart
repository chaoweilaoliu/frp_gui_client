import 'dart:io';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';
import 'package:frp_gui_client/domain/repositories/process_repository.dart';
import 'package:frp_gui_client/data/datasources/process/windows_process_datasource.dart';
import 'package:frp_gui_client/core/utils/frpc_binary_manager.dart';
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
      print('[DEBUG] ProcessRepositoryImpl.startProcess() 开始');
      print('[DEBUG] 配置: ${config.name}');
      
      // 确保配置目录存在
      await _binaryManager.ensureConfigDirectory();
      print('[DEBUG] 配置目录已确保');

      // 生成 TOML 配置文件
      final tomlContent = TomlConverter.configToToml(config);
      print('[DEBUG] TOML 生成完成，长度: ${tomlContent.length}');

      // 验证配置
      final validationError = TomlConverter.validateToml(tomlContent);
      if (validationError != null) {
        throw Exception('配置验证失败: $validationError');
      }
      print('[DEBUG] 配置验证通过');

      // 写入配置文件
      final configPath = await _binaryManager.getConfigPath();
      print('[DEBUG] 配置文件路径: $configPath');
      
      final configFile = File(configPath);
      await configFile.writeAsString(tomlContent);
      print('[DEBUG] 配置文件已写入');

      // 启动进程
      print('[DEBUG] 调用 datasource.start()...');
      await _datasource.start(configPath);
      print('[DEBUG] datasource.start() 完成');
    } catch (e, stack) {
      print('[DEBUG] ProcessRepositoryImpl.startProcess() 异常: $e');
      print('[DEBUG] 堆栈: $stack');
      throw Exception('启动进程失败: $e');
    }
  }

  @override
  Future<void> stopProcess() async {
    try {
      await _datasource.stop();
    } catch (e) {
      throw Exception('停止进程失败: $e');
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
