import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/presentation/widgets/common/app_scaffold.dart';
import 'package:frp_gui_client/presentation/providers/config_provider.dart';
import 'package:frp_gui_client/presentation/widgets/configuration/config_card.dart';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/domain/entities/proxy_config.dart';
import 'package:file_picker/file_picker.dart';
import 'package:frp_gui_client/core/utils/toml_converter.dart';
import 'package:toml/toml.dart';
import 'dart:io';

/// Configuration screen - manage FRP configurations
class ConfigurationScreen extends ConsumerWidget {
  const ConfigurationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configListAsync = ref.watch(configListProvider);

    return AppScaffold(
      title: '配置',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 操作按钮行
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showAddConfigDialog(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('添加配置'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _handleImport(context, ref),
                  icon: const Icon(Icons.file_upload),
                  label: const Text('导入'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // 配置列表
            Expanded(
              child: configListAsync.when(
                data: (configs) {
                  if (configs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 64,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '暂无配置',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '点击"添加配置"创建第一个配置',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: configs.length,
                    itemBuilder: (context, index) {
                      final config = configs[index];
                      return ConfigCard(
                        config: config,
                        onTap: () => _handleConfigTap(context, ref, config),
                        onEdit: () =>
                            _showEditConfigDialog(context, ref, config),
                        onDelete: () => _handleDelete(context, ref, config),
                        onExport: () => _handleExport(context, config),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text('加载配置失败: $error'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleConfigTap(
    BuildContext context,
    WidgetRef ref,
    FrpConfig config,
  ) async {
    if (config.isActive) return;

    try {
      final actions = ref.read(configActionsProvider);
      await actions.setActiveConfig(config.id);

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('已切换到配置: ${config.name}')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('切换配置失败: $e')));
      }
    }
  }

  void _handleDelete(
    BuildContext context,
    WidgetRef ref,
    FrpConfig config,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除配置"${config.name}"吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final actions = ref.read(configActionsProvider);
        await actions.deleteConfig(config.id);

        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('配置已删除')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }

  void _showAddConfigDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _ConfigEditDialog(
        onSave: (config) async {
          try {
            final actions = ref.read(configActionsProvider);
            await actions.addConfig(config);

            if (context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('配置已添加')));
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('添加失败: $e')));
            }
          }
        },
      ),
    );
  }

  void _showEditConfigDialog(
    BuildContext context,
    WidgetRef ref,
    FrpConfig config,
  ) {
    showDialog(
      context: context,
      builder: (context) => _ConfigEditDialog(
        config: config,
        onSave: (updatedConfig) async {
          try {
            final actions = ref.read(configActionsProvider);
            await actions.updateConfig(updatedConfig);

            if (context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('配置已更新')));
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('更新失败: $e')));
            }
          }
        },
      ),
    );
  }

  /// 处理导出配置
  void _handleExport(BuildContext context, FrpConfig config) async {
    try {
      final result = await FilePicker.platform.saveFile(
        dialogTitle: '导出配置',
        fileName: '${config.name}.toml',
        type: FileType.custom,
        allowedExtensions: ['toml'],
      );

      if (result == null) return;

      final tomlContent = TomlConverter.configToToml(config);
      final file = File(result);
      await file.writeAsString(tomlContent);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('配置已导出到: $result')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    }
  }

  /// 处理导入配置
  void _handleImport(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: '导入配置',
        type: FileType.custom,
        allowedExtensions: ['toml'],
      );

      if (result == null || result.files.isEmpty) return;

      final filePath = result.files.first.path;
      if (filePath == null) return;

      final file = File(filePath);
      final content = await file.readAsString();

      // 验证 TOML 内容
      final validationError = TomlConverter.validateToml(content);
      if (validationError != null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('配置文件无效: $validationError')),
          );
        }
        return;
      }

      // 解析 TOML 文件
      final config = await _parseTomlFile(content, filePath);

      if (context.mounted) {
        // 显示导入确认对话框
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('确认导入'),
            content: SizedBox(
              width: 500,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('配置名称: ${config.name}'),
                  Text('服务器: ${config.serverAddr}:${config.serverPort}'),
                  if (config.authToken != null)
                    const Text('认证: Token'),
                  const SizedBox(height: 8),
                  Text('代理数量: ${config.proxies.length}'),
                  if (config.proxies.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text('代理列表:'),
                    ...config.proxies.map((proxy) => Padding(
                      padding: const EdgeInsets.only(left: 16, top: 4),
                      child: Text(
                        '- ${proxy.name} (${proxy.type.toString().split('.').last.toUpperCase()}): '
                        '${proxy.localIp}:${proxy.localPort} -> ${proxy.remotePort ?? "N/A"}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    )),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('导入'),
              ),
            ],
          ),
        );

        if (confirmed == true) {
          try {
            final actions = ref.read(configActionsProvider);
            await actions.addConfig(config);

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('配置"${config.name}"已导入')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('导入失败: $e')),
              );
            }
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导入失败: $e')),
        );
      }
    }
  }

  /// 解析 TOML 文件为配置对象
  Future<FrpConfig> _parseTomlFile(String content, String filePath) async {
    try {
      // 使用 toml 包解析
      final document = TomlDocument.parse(content);
      final data = document.toMap();

      // 提取文件名作为默认配置名
      final fileName = filePath.split(Platform.pathSeparator).last;
      final defaultName = fileName.replaceAll('.toml', '');

      // 解析服务器配置
      final serverAddr = data['serverAddr'] as String? ?? '';
      final serverPort = data['serverPort'] as int? ?? 7000;

      // 解析认证信息
      String? authToken;
      if (data['auth'] is Map) {
        final auth = data['auth'] as Map;
        authToken = auth['token'] as String?;
      }

      // 解析代理列表
      final proxies = <ProxyConfig>[];
      if (data['proxies'] is List) {
        final proxiesList = data['proxies'] as List;
        for (final proxyData in proxiesList) {
          if (proxyData is Map) {
            final name = proxyData['name'] as String? ?? 'proxy';
            final typeStr = proxyData['type'] as String? ?? 'tcp';
            final type = ProxyTypeHelper.fromString(typeStr);
            final localIp = proxyData['localIP'] as String? ?? 
                           proxyData['localIp'] as String? ?? '127.0.0.1';
            final localPort = proxyData['localPort'] as int? ?? 0;
            final remotePort = proxyData['remotePort'] as int?;
            
            String? customDomain;
            if (proxyData['customDomains'] is List) {
              final domains = proxyData['customDomains'] as List;
              if (domains.isNotEmpty) {
                customDomain = domains.first as String?;
              }
            }
            
            final subdomain = proxyData['subdomain'] as String?;

            proxies.add(ProxyConfig.create(
              name: name,
              type: type,
              localIp: localIp,
              localPort: localPort,
              remotePort: remotePort,
              customDomain: customDomain,
              subdomain: subdomain,
            ));
          }
        }
      }

      return FrpConfig.create(
        name: defaultName,
        serverAddr: serverAddr,
        serverPort: serverPort,
        authToken: authToken,
        proxies: proxies,
      );
    } catch (e) {
      throw Exception('解析 TOML 文件失败: $e');
    }
  }
}

/// 配置编辑对话框
class _ConfigEditDialog extends StatefulWidget {
  final FrpConfig? config;
  final Function(FrpConfig) onSave;

  const _ConfigEditDialog({this.config, required this.onSave});

  @override
  State<_ConfigEditDialog> createState() => _ConfigEditDialogState();
}

class _ConfigEditDialogState extends State<_ConfigEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _serverAddrController;
  late TextEditingController _serverPortController;
  late TextEditingController _authTokenController;
  late List<ProxyConfig> _proxies;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.config?.name ?? '');
    _serverAddrController = TextEditingController(
      text: widget.config?.serverAddr ?? '',
    );
    _serverPortController = TextEditingController(
      text: widget.config?.serverPort.toString() ?? '7000',
    );
    _authTokenController = TextEditingController(
      text: widget.config?.authToken ?? '',
    );
    _proxies = List.from(widget.config?.proxies ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serverAddrController.dispose();
    _serverPortController.dispose();
    _authTokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.config == null ? '添加配置' : '编辑配置'),
      content: SizedBox(
        width: 600,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '服务器配置',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: '配置名称',
                    hintText: '例如：我的服务器',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入配置名称';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _serverAddrController,
                  decoration: const InputDecoration(
                    labelText: '服务器地址',
                    hintText: '例如：frp.example.com',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入服务器地址';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _serverPortController,
                  decoration: const InputDecoration(
                    labelText: '服务器端口',
                    hintText: '默认：7000',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入服务器端口';
                    }
                    final port = int.tryParse(value);
                    if (port == null || port < 1 || port > 65535) {
                      return '请输入有效的端口号 (1-65535)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _authTokenController,
                  decoration: const InputDecoration(
                    labelText: '认证 Token（可选）',
                    hintText: '服务器认证令牌',
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '代理配置',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    ElevatedButton.icon(
                      onPressed: _addProxy,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('添加代理'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_proxies.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '暂无代理配置，点击"添加代理"创建',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  ..._proxies.asMap().entries.map((entry) {
                    final index = entry.key;
                    final proxy = entry.value;
                    final typeStr = proxy.type.toString().split('.').last.toUpperCase();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(proxy.name),
                        subtitle: Text(
                          '$typeStr | '
                          '本地: ${proxy.localIp}:${proxy.localPort} | '
                          '远程: ${proxy.remotePort ?? "N/A"}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              onPressed: () => _editProxy(index),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, size: 20),
                              color: Colors.red,
                              onPressed: () => _deleteProxy(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        ElevatedButton(onPressed: _handleSave, child: const Text('保存')),
      ],
    );
  }

  void _addProxy() {
    showDialog(
      context: context,
      builder: (context) => _ProxyEditDialog(
        onSave: (proxy) {
          setState(() {
            _proxies.add(proxy);
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _editProxy(int index) {
    showDialog(
      context: context,
      builder: (context) => _ProxyEditDialog(
        proxy: _proxies[index],
        onSave: (proxy) {
          setState(() {
            _proxies[index] = proxy;
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _deleteProxy(int index) {
    setState(() {
      _proxies.removeAt(index);
    });
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final config =
          widget.config?.copyWith(
            name: _nameController.text,
            serverAddr: _serverAddrController.text,
            serverPort: int.parse(_serverPortController.text),
            authToken: _authTokenController.text.isEmpty
                ? null
                : _authTokenController.text,
            proxies: _proxies,
            updatedAt: DateTime.now(),
          ) ??
          FrpConfig.create(
            name: _nameController.text,
            serverAddr: _serverAddrController.text,
            serverPort: int.parse(_serverPortController.text),
            authToken: _authTokenController.text.isEmpty
                ? null
                : _authTokenController.text,
            proxies: _proxies,
          );

      widget.onSave(config);
    }
  }
}

/// 代理编辑对话框
class _ProxyEditDialog extends StatefulWidget {
  final ProxyConfig? proxy;
  final Function(ProxyConfig) onSave;

  const _ProxyEditDialog({this.proxy, required this.onSave});

  @override
  State<_ProxyEditDialog> createState() => _ProxyEditDialogState();
}

class _ProxyEditDialogState extends State<_ProxyEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _localIpController;
  late TextEditingController _localPortController;
  late TextEditingController _remotePortController;
  late TextEditingController _customDomainController;
  late TextEditingController _subdomainController;
  late ProxyType _selectedType;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.proxy?.name ?? '');
    _localIpController = TextEditingController(
      text: widget.proxy?.localIp ?? '127.0.0.1',
    );
    _localPortController = TextEditingController(
      text: widget.proxy?.localPort.toString() ?? '',
    );
    _remotePortController = TextEditingController(
      text: widget.proxy?.remotePort?.toString() ?? '',
    );
    _customDomainController = TextEditingController(
      text: widget.proxy?.customDomain ?? '',
    );
    _subdomainController = TextEditingController(
      text: widget.proxy?.subdomain ?? '',
    );
    _selectedType = widget.proxy?.type ?? ProxyType.tcp;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _localIpController.dispose();
    _localPortController.dispose();
    _remotePortController.dispose();
    _customDomainController.dispose();
    _subdomainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHttpType = _selectedType == ProxyType.http || 
                       _selectedType == ProxyType.https;

    return AlertDialog(
      title: Text(widget.proxy == null ? '添加代理' : '编辑代理'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: '代理名称',
                    hintText: '例如：ssh、web',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入代理名称';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ProxyType>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: '代理类型',
                  ),
                  items: ProxyType.values.map((type) {
                    final typeStr = type.toString().split('.').last.toUpperCase();
                    return DropdownMenuItem(
                      value: type,
                      child: Text(typeStr),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _localIpController,
                  decoration: const InputDecoration(
                    labelText: '本地 IP',
                    hintText: '默认：127.0.0.1',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入本地 IP';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _localPortController,
                  decoration: const InputDecoration(
                    labelText: '本地端口',
                    hintText: '例如：22、80、3000',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入本地端口';
                    }
                    final port = int.tryParse(value);
                    if (port == null || port < 1 || port > 65535) {
                      return '请输入有效的端口号 (1-65535)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                if (!isHttpType)
                  TextFormField(
                    controller: _remotePortController,
                    decoration: const InputDecoration(
                      labelText: '远程端口',
                      hintText: '服务器端监听的端口',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (!isHttpType && (value == null || value.isEmpty)) {
                        return '请输入远程端口';
                      }
                      if (value != null && value.isNotEmpty) {
                        final port = int.tryParse(value);
                        if (port == null || port < 1 || port > 65535) {
                          return '请输入有效的端口号 (1-65535)';
                        }
                      }
                      return null;
                    },
                  ),
                if (isHttpType) ...[
                  TextFormField(
                    controller: _customDomainController,
                    decoration: const InputDecoration(
                      labelText: '自定义域名（可选）',
                      hintText: '例如：example.com',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _subdomainController,
                    decoration: const InputDecoration(
                      labelText: '子域名（可选）',
                      hintText: '例如：app',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        ElevatedButton(onPressed: _handleSave, child: const Text('保存')),
      ],
    );
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final proxy = ProxyConfig.create(
        name: _nameController.text,
        type: _selectedType,
        localIp: _localIpController.text,
        localPort: int.parse(_localPortController.text),
        remotePort: _remotePortController.text.isEmpty
            ? null
            : int.parse(_remotePortController.text),
        customDomain: _customDomainController.text.isEmpty
            ? null
            : _customDomainController.text,
        subdomain: _subdomainController.text.isEmpty
            ? null
            : _subdomainController.text,
      );

      widget.onSave(proxy);
    }
  }
}
