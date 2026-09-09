// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/presentation/widgets/common/app_scaffold.dart';
import 'package:frp_gui_client/presentation/providers/connection_provider.dart';
import 'package:frp_gui_client/presentation/providers/config_provider.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/domain/entities/process_state.dart';
import 'package:url_launcher/url_launcher.dart';

/// Home screen - main dashboard
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionStateAsync = ref.watch(connectionStateProvider);
    final activeConfigAsync = ref.watch(activeConfigProvider);

    return AppScaffold(
      title: '首页',
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 连接状态卡片
              connectionStateAsync.when(
                data: (connectionState) => Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        // 状态图标
                        _buildStatusIcon(connectionState),
                        const SizedBox(height: 24),
                        // 状态文本
                        Text(
                          connectionState.displayText,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 32),
                        // 连接/断开按钮
                        _buildConnectionButton(context, ref, connectionState),
                      ],
                    ),
                  ),
                ),
                loading: () => Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 24),
                        Text(
                          '加载中...',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                error: (error, stack) => Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        const Icon(Icons.error, size: 80, color: Colors.red),
                        const SizedBox(height: 24),
                        Text(
                          '加载失败',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // 当前配置信息
              activeConfigAsync.when(
                data: (config) {
                  if (config == null) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 48,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '未选择配置',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '请前往配置页面添加并激活一个配置',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return GestureDetector(
                    onDoubleTap: () => _showConfigDetails(context, config),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '当前配置',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Tooltip(
                                  message: '双击查看详细信息',
                                  child: Icon(
                                    Icons.info_outline,
                                    size: 20,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow(
                              context,
                              Icons.label,
                              '名称',
                              config.name,
                            ),
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              context,
                              Icons.dns,
                              '服务器',
                              '${config.serverAddr}:${config.serverPort}',
                            ),
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              context,
                              Icons.router,
                              '代理数量',
                              '${config.proxies.length} 个',
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                loading: () => const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (error, stack) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text('加载配置失败：${errorMessage(error)}'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(ProcessState state) {
    IconData icon;
    Color color;

    switch (state) {
      case ProcessState.stopped:
        icon = Icons.stop_circle_outlined;
        color = Colors.grey;
        break;
      case ProcessState.starting:
      case ProcessState.stopping:
        icon = Icons.sync;
        color = Colors.orange;
        break;
      case ProcessState.running:
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case ProcessState.error:
        icon = Icons.error;
        color = Colors.red;
        break;
    }

    return Icon(icon, size: 80, color: color);
  }

  Widget _buildConnectionButton(
    BuildContext context,
    WidgetRef ref,
    ProcessState state,
  ) {
    final isLoading = state.isTransitioning;
    final canConnect = state.canStart;
    final canDisconnect = state.canStop;

    if (isLoading) {
      return const SizedBox(
        width: 200,
        height: 56,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (canConnect) {
      return SizedBox(
        width: 200,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: () => _handleConnect(context, ref),
          icon: const Icon(Icons.play_arrow),
          label: const Text('连接', style: TextStyle(fontSize: 18)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      );
    }

    if (canDisconnect) {
      return SizedBox(
        width: 200,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: () => _handleDisconnect(context, ref),
          icon: const Icon(Icons.stop),
          label: const Text('断开', style: TextStyle(fontSize: 18)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Future<void> _handleConnect(BuildContext context, WidgetRef ref) async {
    try {
      final actions = ref.read(connectionActionsProvider);
      await actions.connect();

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('连接成功')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('连接失败：${errorMessage(e)}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _handleDisconnect(BuildContext context, WidgetRef ref) async {
    try {
      final actions = ref.read(connectionActionsProvider);
      await actions.disconnect();

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('已断开连接')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('断开失败：${errorMessage(e)}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showConfigDetails(BuildContext context, dynamic config) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: 500,
          height: 600,
          child: Column(
            children: [
              // 标题栏
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info,
                      size: 20,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '配置详情',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              // 内容区域
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // 连接信息
                    Text(
                      '连接信息',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildCompactInfoCard(
                      context,
                      children: [
                        _buildCompactRow(context, '配置名称', config.name),
                        _buildCompactRow(context, '服务器地址', config.serverAddr),
                        _buildCompactRow(
                          context,
                          '服务器端口',
                          config.serverPort.toString(),
                        ),
                        if (config.authToken != null)
                          _buildCompactRow(context, '认证方式', 'Token'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // 端口转发信息
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '端口转发',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                        Text(
                          '共 ${config.proxies.length} 个',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (config.proxies.isEmpty)
                      _buildCompactInfoCard(
                        context,
                        children: [
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                '暂无代理配置',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      ...config.proxies.map((proxy) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildCompactProxyCard(context, config, proxy),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactInfoCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildCompactRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactProxyCard(
    BuildContext context,
    dynamic config,
    dynamic proxy,
  ) {
    final typeStr = proxy.type.toString().split('.').last.toUpperCase();

    // 构建访问 URL（使用服务器地址）
    String? accessUrl;
    if (proxy.remotePort != null) {
      // 对于 TCP/UDP 类型，使用服务器地址 + 远程端口
      accessUrl = 'http://${config.serverAddr}:${proxy.remotePort}';
    } else if (proxy.customDomain != null) {
      // 对于 HTTP/HTTPS 类型，使用自定义域名
      accessUrl = 'http://${proxy.customDomain}';
    } else if (proxy.subdomain != null) {
      // 对于子域名类型，使用子域名 + 服务器地址
      accessUrl = 'http://${proxy.subdomain}.${config.serverAddr}';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  typeStr,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  proxy.name,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (accessUrl != null)
                IconButton(
                  icon: const Icon(Icons.open_in_new, size: 18),
                  onPressed: () => _launchProxyUrl(context, accessUrl!),
                  tooltip: '在浏览器中打开\n$accessUrl',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  color: Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
          const SizedBox(height: 8),
          _buildProxyInfoRow(
            context,
            '本地地址',
            '${proxy.localIp}:${proxy.localPort}',
          ),
          if (proxy.remotePort != null)
            _buildProxyInfoRow(context, '远程端口', proxy.remotePort.toString()),
          if (proxy.customDomain != null)
            _buildProxyInfoRow(context, '自定义域名', proxy.customDomain),
          if (proxy.subdomain != null)
            _buildProxyInfoRow(context, '子域名', proxy.subdomain),
          if (accessUrl != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 70,
                    child: Text(
                      '访问地址',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      accessUrl,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProxyInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchProxyUrl(BuildContext context, String urlString) async {
    try {
      final url = Uri.parse(urlString);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('无法打开链接: $urlString')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('打开链接失败: $e')));
      }
    }
  }
}
