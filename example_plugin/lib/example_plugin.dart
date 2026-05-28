/// 示例工具箱插件
///
/// 功能：文本大小写转换工具
///
/// 使用方法：
/// 1. 将此文件夹复制到工具箱 plugins/ 目录
/// 2. 在工具箱中启用此插件
library example_plugin;

import 'package:flutter/material.dart';

// ============================================================================
// 插件接口定义（独立运行时使用，实际开发时从工具箱SDK导入）
// ============================================================================

class PluginMetadata {
  final String id;
  final String name;
  final String description;
  final String version;
  final String author;
  final IconData icon;
  final List<String> tags;
  final String category;

  const PluginMetadata({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    this.author = 'Unknown',
    required this.icon,
    this.tags = const [],
    this.category = 'other',
  });
}

class ToolResult {
  final bool success;
  final dynamic data;
  final String? error;

  const ToolResult({required this.success, this.data, this.error});

  factory ToolResult.success(dynamic data) =>
      ToolResult(success: true, data: data);
  factory ToolResult.failure(String error) =>
      ToolResult(success: false, error: error);
}

abstract class ToolPlugin {
  PluginMetadata get metadata;
  Future<ToolResult> execute(Map<String, dynamic> params);
  Widget buildUI(BuildContext context, Function(ToolResult) onResult);
}

// ============================================================================
// 插件实现
// ============================================================================

/// 文本大小写转换插件
class TextCasePlugin extends ToolPlugin {
  @override
  PluginMetadata get metadata => const PluginMetadata(
    id: 'com.example.text_case',
    name: '文本大小写转换',
    description: '将文本转换为大写、小写、首字母大写等格式',
    version: '1.0.0',
    author: 'Example Author',
    icon: Icons.text_fields,
    tags: ['text', 'case', 'convert'],
    category: 'text',
  );

  @override
  Future<ToolResult> execute(Map<String, dynamic> params) async {
    try {
      final input = params['input'] as String? ?? '';
      final mode = params['mode'] as String? ?? 'upper';

      if (input.isEmpty) {
        return ToolResult.failure('请输入文本');
      }

      String result;
      switch (mode) {
        case 'upper':
          result = input.toUpperCase();
          break;
        case 'lower':
          result = input.toLowerCase();
          break;
        case 'capitalize':
          result = input.split(' ').map((word) {
            if (word.isEmpty) return word;
            return word[0].toUpperCase() + word.substring(1).toLowerCase();
          }).join(' ');
          break;
        case 'title':
          result = input.split('\n').map((line) {
            return line.split(' ').map((word) {
              if (word.isEmpty) return word;
              return word[0].toUpperCase() + word.substring(1).toLowerCase();
            }).join(' ');
          }).join('\n');
          break;
        case 'toggle':
          result = input.split('').map((char) {
            if (char == char.toUpperCase()) {
              return char.toLowerCase();
            }
            return char.toUpperCase();
          }).join();
          break;
        default:
          result = input;
      }

      return ToolResult.success(result);
    } catch (e) {
      return ToolResult.failure('转换失败: $e');
    }
  }

  @override
  Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
    return _TextCaseUI(onResult: onResult);
  }
}

// ============================================================================
// 插件UI
// ============================================================================

class _TextCaseUI extends StatefulWidget {
  final Function(ToolResult) onResult;

  const _TextCaseUI({required this.onResult});

  @override
  State<_TextCaseUI> createState() => _TextCaseUIState();
}

class _TextCaseUIState extends State<_TextCaseUI> {
  final _inputController = TextEditingController();
  final _outputController = TextEditingController();
  String _selectedMode = 'upper';

  final _modes = const [
    ('upper', '全部大写', Icons.arrow_upward),
    ('lower', '全部小写', Icons.arrow_downward),
    ('capitalize', '首字母大写', Icons.format_size),
    ('title', '标题格式', Icons.title),
    ('toggle', '大小写切换', Icons.swap_vert),
  ];

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _convert() {
    final plugin = TextCasePlugin();
    plugin.execute({
      'input': _inputController.text,
      'mode': _selectedMode,
    }).then((result) {
      if (result.success) {
        _outputController.text = result.data as String;
      }
      widget.onResult(result);
    });
  }

  void _swapText() {
    final temp = _inputController.text;
    _inputController.text = _outputController.text;
    _outputController.text = temp;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 输入区
          Expanded(
            child: TextField(
              controller: _inputController,
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(
                labelText: '输入文本',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 转换模式选择
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _modes.map((mode) {
              return ChoiceChip(
                label: Text(mode.$2),
                selected: _selectedMode == mode.$1,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedMode = mode.$1);
                  }
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          // 操作按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _swapText,
                icon: const Icon(Icons.swap_vert),
                label: const Text('交换'),
              ),
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: _convert,
                icon: const Icon(Icons.play_arrow),
                label: const Text('转换'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 输出区
          Expanded(
            child: TextField(
              controller: _outputController,
              maxLines: null,
              expands: true,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: '转换结果',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
