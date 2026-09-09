// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/presentation/widgets/common/app_scaffold.dart';
import 'package:frp_gui_client/presentation/providers/settings_provider.dart';
import 'package:frp_gui_client/presentation/providers/theme_provider.dart';
import 'package:frp_gui_client/presentation/providers/config_provider.dart';
import 'package:frp_gui_client/presentation/providers/log_provider.dart';
import 'package:frp_gui_client/presentation/providers/connection_provider.dart';
import 'package:frp_gui_client/domain/entities/app_settings.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/core/utils/autostart_manager.dart';
import 'package:frp_gui_client/core/utils/frpc_binary_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// 设置页面
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _debugMode = false;
  String? _debugInfo;
  bool _loading = false;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _version = 'v${info.version}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final appThemeMode = ref.watch(appThemeModeProvider);
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.value;

    return AppScaffold(
      title: '设置',
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSection(
            context,
            title: '外观',
            children: [
              ListTile(
                title: const Text('主题模式'),
                subtitle: Text(_getThemeModeText(appThemeMode)),
                trailing: SegmentedButton<AppThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: AppThemeMode.light,
                      icon: Icon(Icons.light_mode, size: 16),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.dark,
                      icon: Icon(Icons.dark_mode, size: 16),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.auto,
                      icon: Icon(Icons.brightness_auto, size: 16),
                    ),
                  ],
                  selected: {appThemeMode},
                  onSelectionChanged: (Set<AppThemeMode> selected) {
                    ref
                        .read(appThemeModeProvider.notifier)
                        .setThemeMode(selected.first);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: '连接',
            children: [
              SwitchListTile(
                title: const Text('自动重连'),
                subtitle: const Text('连接断开后自动尝试重新连接'),
                value: settings?.autoReconnect ?? false,
                onChanged: settings == null
                    ? null
                    : (value) => ref
                          .read(settingsProvider.notifier)
                          .setAutoReconnect(value),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: '系统',
            children: [
              if (Platform.isWindows)
                SwitchListTile(
                  title: const Text('开机自启动'),
                  subtitle: const Text('Windows 启动时自动运行'),
                  value: settings?.launchAtStartup ?? false,
                  onChanged: settings == null
                      ? null
                      : (value) => ref
                            .read(settingsProvider.notifier)
                            .setLaunchAtStartup(value),
                ),
              if (Platform.isWindows)
                SwitchListTile(
                  title: const Text('最小化到托盘'),
                  subtitle: const Text('关闭窗口时最小化到系统托盘'),
                  value: settings?.minimizeToTray ?? false,
                  onChanged: settings == null
                      ? null
                      : (value) => ref
                            .read(settingsProvider.notifier)
                            .setMinimizeToTray(value),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: '数据',
            children: [
              ListTile(
                title: const Text('清除所有数据'),
                subtitle: const Text('删除所有配置和日志'),
                trailing: const Icon(Icons.delete_forever, color: Colors.red),
                onTap: () => _showClearDataDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: '开发者',
            children: [
              SwitchListTile(
                title: const Text('调试模式'),
                subtitle: const Text('显示详细的调试信息'),
                value: _debugMode,
                onChanged: (value) {
                  setState(() {
                    _debugMode = value;
                    if (!value) {
                      _debugInfo = null;
                    }
                  });
                },
              ),
              if (_debugMode) ...[
                const Divider(),
                ListTile(
                  title: const Text('加载调试信息'),
                  trailing: _loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  onTap: _loading ? null : _loadDebugInfo,
                ),
                if (_debugInfo != null)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: SelectableText(
                        _debugInfo!,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: '关于',
            children: [
              ListTile(title: const Text('版本'), subtitle: Text(_version)),
              ListTile(
                title: const Text('项目仓库'),
                subtitle: const Text(
                  'github.com/chaoweilaoliu/frp_gui_client',
                ),
                trailing: const Icon(Icons.open_in_new, color: Colors.grey),
                onTap:
                    () => _launchUrl(
                      'https://github.com/chaoweilaoliu/frp_gui_client',
                    ),
              ),
              ListTile(
                title: const Text('开源许可'),
                subtitle: const Text(
                  'Apache License 2.0（本软件及 frp 等第三方组件）',
                ),
                trailing: const Icon(Icons.open_in_new, color: Colors.grey),
                onTap:
                    () => _launchUrl(
                      'https://github.com/chaoweilaoliu/frp_gui_client/blob/main/LICENSE',
                    ),
              ),
              ListTile(
                title: const Text('frp 项目'),
                subtitle: const Text('本客户端基于的开源内网穿透工具'),
                trailing: const Icon(Icons.open_in_new, color: Colors.grey),
                onTap: () => _launchUrl('https://github.com/fatedier/frp'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Future<void> _loadDebugInfo() async {
    setState(() {
      _loading = true;
    });

    final buffer = StringBuffer();
    final manager = FrpcBinaryManager();

    try {
      buffer.writeln('=== 系统信息 ===');
      buffer.writeln('操作系统: ${Platform.operatingSystem}');
      buffer.writeln('操作系统版本: ${Platform.operatingSystemVersion}');
      buffer.writeln('当前工作目录: ${Directory.current.path}');
      buffer.writeln('可执行文件: ${Platform.resolvedExecutable}');
      buffer.writeln();

      buffer.writeln('=== FRP 信息 ===');
      final frpcPath = await manager.getFrpcPath();
      buffer.writeln('frpc 路径: $frpcPath');

      final frpcFile = File(frpcPath);
      final frpcExists = frpcFile.existsSync();
      buffer.writeln('frpc 存在: $frpcExists');

      if (frpcExists) {
        buffer.writeln('frpc 大小: ${frpcFile.lengthSync()} 字节');
        final version = await manager.getFrpcVersion();
        buffer.writeln('frpc 版本: ${version ?? "未知"}');
      }
      buffer.writeln();

      buffer.writeln('=== 配置信息 ===');
      final configPath = await manager.getConfigPath();
      buffer.writeln('配置路径: $configPath');

      final configFile = File(configPath);
      final configExists = configFile.existsSync();
      buffer.writeln('配置存在: $configExists');

      if (configExists) {
        final content = await configFile.readAsString();
        buffer.writeln('配置大小: ${content.length} 字节');
        buffer.writeln('\n配置内容:\n$content');
      }
    } catch (e) {
      buffer.writeln('\n错误: $e');
    }

    setState(() {
      _debugInfo = buffer.toString();
      _loading = false;
    });
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除所有数据'),
        content: const Text(
          '此操作将删除所有配置、日志和应用数据。\n\n'
          '此操作不可恢复，确定要继续吗？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _handleClearAllData();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('清除'),
          ),
        ],
      ),
    );
  }

  /// 清除所有数据：断开连接、清空日志/配置、设置重置为默认
  Future<void> _handleClearAllData() async {
    setState(() => _loading = true);
    try {
      // 正在运行时先断开
      final connectionActions = ref.read(connectionActionsProvider);
      if (connectionActions.isRunning) {
        await connectionActions.disconnect();
      }

      await ref.read(logActionsProvider).clearLogs();
      await ref.read(configRepositoryProvider).clearAll();
      await ref
          .read(settingsRepositoryProvider)
          .saveSettings(AppSettings.defaultSettings);

      // 开机自启是系统级状态，跟随设置复位（尽力而为）
      try {
        await AutostartManager.disable();
      } catch (_) {}

      // 刷新界面状态
      ref.invalidate(configListProvider);
      ref.invalidate(activeConfigProvider);
      ref.invalidate(settingsProvider);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('已清除所有数据')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('清除失败：${errorMessage(e)}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _launchUrl(String urlString) async {
    final url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('无法打开链接: $urlString')));
      }
    }
  }

  String _getThemeModeText(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return '浅色';
      case AppThemeMode.dark:
        return '深色';
      case AppThemeMode.auto:
        return '自动（根据时间）';
    }
  }
}
