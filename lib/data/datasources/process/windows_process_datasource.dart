// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:frp_gui_client/domain/entities/process_state.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/core/utils/frpc_binary_manager.dart';

/// Windows 平台进程数据源
class WindowsProcessDatasource {
  Process? _process;
  final _stateController = StreamController<ProcessState>.broadcast();
  final _outputController = StreamController<String>.broadcast();
  ProcessState _currentState = ProcessState.stopped;
  final FrpcBinaryManager _binaryManager;

  WindowsProcessDatasource({FrpcBinaryManager? binaryManager})
    : _binaryManager = binaryManager ?? FrpcBinaryManager() {
    // 立即发送初始状态
    _stateController.add(_currentState);
  }

  /// 获取当前状态
  ProcessState get currentState => _currentState;

  /// 获取状态流
  Stream<ProcessState> get stateStream => _stateController.stream;

  /// 获取输出流
  Stream<String> get outputStream => _outputController.stream;

  /// 是否正在运行
  bool get isRunning =>
      _process != null && _currentState == ProcessState.running;

  /// 启动进程
  ///
  /// [configPath] 配置文件路径
  Future<void> start(String configPath) async {
    if (isRunning) {
      throw const ConnectionException('FRP 已在运行中', tip: '请先断开当前连接');
    }

    try {
      _updateState(ProcessState.starting);
      _outputController.add('[SYSTEM] 开始启动 frpc 进程...');

      // 确保 frpc 存在
      await _binaryManager.ensureFrpcExists();
      _outputController.add('[SYSTEM] frpc 二进制文件检查完成');

      // 获取 frpc 路径
      final frpcPath = await _binaryManager.getFrpcPath();
      _outputController.add('[SYSTEM] frpc 路径: $frpcPath');

      // 检查 frpc 文件是否存在
      final frpcFile = File(frpcPath);
      if (!frpcFile.existsSync()) {
        throw BinaryException('frpc 程序文件缺失', tip: '请重新安装客户端', cause: frpcPath);
      }
      _outputController.add(
        '[SYSTEM] frpc 文件存在，大小: ${frpcFile.lengthSync()} 字节',
      );

      // 检查配置文件
      _outputController.add('[SYSTEM] 配置文件路径: $configPath');
      final configFile = File(configPath);
      if (!configFile.existsSync()) {
        throw const StorageException('配置文件生成失败', tip: '请重试或检查磁盘空间');
      }

      final configContent = await configFile.readAsString();
      _outputController.add('[SYSTEM] 配置文件大小: ${configContent.length} 字节');
      _outputController.add('[SYSTEM] 配置内容:\n$configContent');

      // 启动进程
      _outputController.add('[SYSTEM] 执行命令: $frpcPath -c $configPath');
      _process = await Process.start(frpcPath, [
        '-c',
        configPath,
      ], mode: ProcessStartMode.normal);

      _outputController.add('[SYSTEM] 进程已启动，PID: ${_process!.pid}');

      // 监听标准输出
      _process!.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
            _outputController.add('[STDOUT] $line');
          }, onError: (error) => _outputController.addError(error));

      // 监听错误输出
      _process!.stderr
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
            _outputController.add('[STDERR] $line');
          }, onError: (error) => _outputController.addError(error));

      // 监听进程退出
      unawaited(
        _process!.exitCode.then((exitCode) {
          _outputController.add('[SYSTEM] 进程退出，退出码: $exitCode');

          // 检查是否是主动停止
          if (_currentState == ProcessState.stopping) {
            // 正常停止
            _outputController.add('[SYSTEM] 进程正常停止');
            _updateState(ProcessState.stopped);
          } else if (_currentState == ProcessState.running) {
            // 运行中异常退出
            _outputController.add('[SYSTEM] 进程异常退出');
            _updateState(ProcessState.error);
          } else {
            // 启动阶段退出（启动失败）
            _outputController.add('[SYSTEM] 进程启动失败');
            _updateState(ProcessState.error);
          }
          _process = null;
        }),
      );

      // 等待一小段时间确保进程启动
      await Future.delayed(const Duration(milliseconds: 500));

      // 检查进程是否还在运行
      if (_process != null) {
        _updateState(ProcessState.running);
        _outputController.add('[SYSTEM] FRP 客户端已启动');
      } else {
        throw const ConnectionException('frpc 进程启动失败');
      }
    } on AppException catch (e) {
      _updateState(ProcessState.error);
      _outputController.add('[ERROR] 启动失败: $e');
      rethrow;
    } catch (e) {
      _updateState(ProcessState.error);
      _outputController.add('[ERROR] 启动失败: $e');
      throw ConnectionException('frpc 启动失败', cause: e);
    }
  }

  /// 停止进程
  Future<void> stop() async {
    if (_process == null) {
      return;
    }

    try {
      _updateState(ProcessState.stopping);
      _outputController.add('[SYSTEM] 正在停止 FRP 客户端...');

      // 尝试优雅关闭
      _process!.kill(ProcessSignal.sigterm);

      // 等待进程退出，最多等待 5 秒
      final exitCode = await _process!.exitCode.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          // 超时后强制杀死
          _process?.kill(ProcessSignal.sigkill);
          return -1;
        },
      );

      _outputController.add('[SYSTEM] FRP 客户端已停止 (退出码: $exitCode)');
      _process = null;
      _updateState(ProcessState.stopped);
    } on AppException {
      _updateState(ProcessState.error);
      rethrow;
    } catch (e) {
      _updateState(ProcessState.error);
      _outputController.add('[ERROR] 停止失败: $e');
      throw ConnectionException('frpc 停止失败', cause: e);
    }
  }

  /// 更新状态
  void _updateState(ProcessState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  /// 释放资源
  Future<void> dispose() async {
    if (isRunning) {
      await stop();
    }
    await _stateController.close();
    await _outputController.close();
  }
}
