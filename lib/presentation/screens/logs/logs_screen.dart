// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/presentation/widgets/common/app_scaffold.dart';
import 'package:frp_gui_client/presentation/providers/log_provider.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/presentation/widgets/logs/log_entry_widget.dart';
import 'package:frp_gui_client/domain/entities/log_entry.dart';
import 'package:file_picker/file_picker.dart';

/// Logs screen - view application logs
class LogsScreen extends ConsumerStatefulWidget {
  const LogsScreen({super.key});

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final List<LogEntry> _displayedLogs = [];

  @override
  void initState() {
    super.initState();
    _loadHistoricalLogs();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHistoricalLogs() async {
    final logs = await ref.read(historicalLogsProvider.future);
    setState(() {
      _displayedLogs.addAll(logs);
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final levelFilter = ref.watch(logLevelFilterProvider);
    final searchQuery = ref.watch(logSearchQueryProvider);

    // 监听新日志
    ref.listen<AsyncValue<LogEntry>>(logStreamProvider, (previous, next) {
      next.whenData((entry) {
        setState(() {
          _displayedLogs.add(entry);
        });
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      });
    });

    // 过滤日志
    final filteredLogs = _displayedLogs.where((log) {
      // 级别过滤
      if (!levelFilter.contains(log.level)) return false;

      // 搜索过滤
      if (searchQuery.isNotEmpty &&
          !log.message.toLowerCase().contains(searchQuery.toLowerCase())) {
        return false;
      }

      return true;
    }).toList();

    return AppScaffold(
      title: '日志',
      body: Column(
        children: [
          // 工具栏
          _buildToolbar(context, levelFilter),
          const Divider(height: 1),
          // 日志列表
          Expanded(
            child: filteredLogs.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: filteredLogs.length,
                    itemBuilder: (context, index) {
                      return LogEntryWidget(entry: filteredLogs[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context, Set<LogLevel> levelFilter) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          // 搜索框
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索日志...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onChanged: (value) {
                ref.read(logSearchQueryProvider.notifier).state = value;
              },
            ),
          ),
          const SizedBox(width: 8),
          // 级别过滤按钮
          _buildLevelFilterButton(
            context,
            LogLevel.info,
            levelFilter,
            Colors.blue,
          ),
          _buildLevelFilterButton(
            context,
            LogLevel.warning,
            levelFilter,
            Colors.orange,
          ),
          _buildLevelFilterButton(
            context,
            LogLevel.error,
            levelFilter,
            Colors.red,
          ),
          const SizedBox(width: 8),
          // 清空按钮
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: '清空日志',
            onPressed: _handleClearLogs,
          ),
          // 导出按钮
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: '导出日志',
            onPressed: _handleExportLogs,
          ),
        ],
      ),
    );
  }

  Widget _buildLevelFilterButton(
    BuildContext context,
    LogLevel level,
    Set<LogLevel> currentFilter,
    Color color,
  ) {
    final isActive = currentFilter.contains(level);

    return FilterChip(
      label: Text(level.displayText),
      selected: isActive,
      onSelected: (selected) {
        final newFilter = Set<LogLevel>.from(currentFilter);
        if (selected) {
          newFilter.add(level);
        } else {
          newFilter.remove(level);
        }
        ref.read(logLevelFilterProvider.notifier).state = newFilter;
      },
      selectedColor: color.withValues(alpha: 0.3),
      checkmarkColor: color,
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.article_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text('暂无日志', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            '启动连接后将显示日志',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleClearLogs() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空日志'),
        content: const Text('确定要清空所有日志吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final actions = ref.read(logActionsProvider);
        await actions.clearLogs();
        setState(() {
          _displayedLogs.clear();
        });

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('日志已清空')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('清空失败：${errorMessage(e)}'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _handleExportLogs() async {
    final now = DateTime.now();
    final fileName =
        'frp_logs_${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}.txt';

    // 保存对话框选择位置；直接返回避免把文件写到不可预期的工作目录
    final savePath = await FilePicker.platform.saveFile(
      dialogTitle: '导出日志',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );
    if (savePath == null) return;

    try {
      final actions = ref.read(logActionsProvider);
      await actions.exportLogs(savePath);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('日志已导出到: $savePath')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('导出失败：${errorMessage(e)}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
