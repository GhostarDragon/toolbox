import 'package:flutter/material.dart';
import '../../core/plugin_interface.dart';

class PluginDetailPage extends StatefulWidget {
  final ToolPlugin plugin;

  const PluginDetailPage({super.key, required this.plugin});

  @override
  State<PluginDetailPage> createState() => _PluginDetailPageState();
}

class _PluginDetailPageState extends State<PluginDetailPage> {
  ToolResult? _lastResult;

  @override
  Widget build(BuildContext context) {
    final meta = widget.plugin.metadata;

    return Scaffold(
      appBar: AppBar(
        title: Text(meta.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showPluginInfo(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // 插件信息栏
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Row(
              children: [
                Icon(meta.icon, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meta.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'v${meta.version} · ${meta.author}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 插件UI
          Expanded(
            child: widget.plugin.buildUI(context, (result) {
              setState(() => _lastResult = result);
            }),
          ),
          // 结果显示区
          if (_lastResult != null) _buildResultBar(),
        ],
      ),
    );
  }

  Widget _buildResultBar() {
    final result = _lastResult!;
    return Container(
      padding: const EdgeInsets.all(12),
      color: result.success
          ? Colors.green.withOpacity(0.1)
          : Colors.red.withOpacity(0.1),
      child: Row(
        children: [
          Icon(
            result.success ? Icons.check_circle : Icons.error,
            color: result.success ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              result.success ? '执行成功' : '错误: ${result.error}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showPluginInfo(BuildContext context) {
    final meta = widget.plugin.metadata;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(meta.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('描述: ${meta.description}'),
            Text('版本: ${meta.version}'),
            Text('作者: ${meta.author}'),
            Text('分类: ${meta.category.name}'),
            if (meta.tags.isNotEmpty) Text('标签: ${meta.tags.join(', ')}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}
