import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/plugin_interface.dart';

class JsonFormatterPlugin extends ToolPlugin {
  @override
  PluginMetadata get metadata => const PluginMetadata(
        id: 'json_formatter',
        name: 'JSON格式化',
        description: '格式化、压缩和验证JSON数据',
        version: '1.0.0',
        author: 'Toolbox',
        icon: Icons.data_object,
        tags: ['json', '格式化', '压缩', '验证'],
        category: PluginCategory.data,
      );

  @override
  Future<ToolResult> execute(Map<String, dynamic> params) async {
    final input = params['input'] as String? ?? '';
    final compress = params['compress'] as bool? ?? false;

    if (input.isEmpty) {
      return ToolResult.failure('请输入JSON数据');
    }

    try {
      final jsonObject = json.decode(input);
      final formatted = compress
          ? json.encode(jsonObject)
          : const JsonEncoder.withIndent('  ').convert(jsonObject);
      return ToolResult.success(formatted);
    } catch (e) {
      return ToolResult.failure('JSON格式错误: $e');
    }
  }

  @override
  Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
    return _JsonFormatterUI(onResult: onResult);
  }
}

class _JsonFormatterUI extends StatefulWidget {
  final Function(ToolResult) onResult;

  const _JsonFormatterUI({required this.onResult});

  @override
  State<_JsonFormatterUI> createState() => _JsonFormatterUIState();
}

class _JsonFormatterUIState extends State<_JsonFormatterUI> {
  final _inputController = TextEditingController();
  final _outputController = TextEditingController();
  bool _compress = false;

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _format() {
    final plugin = JsonFormatterPlugin();
    plugin.execute({
      'input': _inputController.text,
      'compress': _compress,
    }).then((result) {
      if (result.success) {
        _outputController.text = result.data as String;
      }
      widget.onResult(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(
                labelText: '输入JSON',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilterChip(
                label: const Text('压缩'),
                selected: _compress,
                onSelected: (v) => setState(() => _compress = v),
              ),
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: _format,
                icon: const Icon(Icons.play_arrow),
                label: const Text('格式化'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TextField(
              controller: _outputController,
              maxLines: null,
              expands: true,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: '输出结果',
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
