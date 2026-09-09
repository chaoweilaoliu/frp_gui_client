// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:frp_gui_client/presentation/widgets/common/app_scaffold.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: '帮助',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            '使用帮助',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _buildSection(
            context,
            icon: Icons.home_outlined,
            title: '首页',
            content: '查看当前连接状态和配置信息。点击连接按钮可以启动或停止 FRP 连接。',
          ),
          _buildSection(
            context,
            icon: Icons.settings_outlined,
            title: '配置管理',
            content:
                '管理 FRP 配置文件。\n\n'
                '• 添加配置：点击右上角"+"按钮\n'
                '• 编辑配置：点击配置卡片的编辑按钮\n'
                '• 删除配置：点击配置卡片的删除按钮\n'
                '• 切换配置：点击配置卡片即可切换到该配置',
          ),
          _buildSection(
            context,
            icon: Icons.article_outlined,
            title: '日志',
            content:
                '查看 FRP 连接日志。\n\n'
                '• 实时显示连接状态和错误信息\n'
                '• 支持日志级别过滤\n'
                '• 可以清空或导出日志',
          ),
          _buildSection(
            context,
            icon: Icons.settings,
            title: '设置',
            content:
                '配置应用程序选项。\n\n'
                '• 主题切换：浅色/深色模式\n'
                '• 开机自启动\n'
                '• 系统托盘设置\n'
                '• 查看版本信息',
          ),
          const SizedBox(height: 32),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.tips_and_updates_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '快速开始',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '1. 在"配置管理"中添加 FRP 服务器配置\n'
                    '2. 填写服务器地址、端口和认证信息\n'
                    '3. 配置需要映射的端口\n'
                    '4. 返回首页，点击"连接"按钮\n'
                    '5. 在"日志"页面查看连接状态',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(content, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
