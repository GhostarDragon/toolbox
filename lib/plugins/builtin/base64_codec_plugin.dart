import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/plugin_interface.dart';

class Base64CodecPlugin extends ToolPlugin {
  @override
  PluginMetadata get metadata => const PluginMetadata(
        id: 'base64_codec',
        name: 'Base64编解码',
        description: 'Base64编码和解码工具',
        version: '1.0.0',
        author: 'Toolbox',
        icon: Icons.code,
        tags: ['base64', '编码', '解码', '转换'],
        category: PluginCategory.developer,
      );

  @override
  Future<ToolResult> execute(Map<String, dynamic> params) async {
    final input = params['input'] as String? ?? '';
    final isEncode = params['encode'] as bool? ?? true;

    if (input.isEmpty) {
      return ToolResult.failure('请输入内容');
    }

    try {
      if (isEncode) {
        final encoded = base64Encode(utf8.encode(input));
        return ToolResult.success(encoded);
      } else {
        final decoded = utf8.decode(base64Decode(input));
        return ToolResult.success(decoded);
      }
    } catch (e) {
      return ToolResult.failure('操作失败: $e');
    }
  }

  @override
  Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
    return _Base64CodecUI(onResult: onResult);
  }
}

class _Base64CodecUI extends StatefulWidget {
  final Function(ToolResult) onResult;

  const _Base64CodecUI({required this.onResult});

  @override
  State<_Base64CodecUI> createState() => _Base64CodecUIState();
}

class _Base64CodecUIState extends State<_Base64CodecUI> {
  final _inputController = TextEditingController();
  final _outputController = TextEditingController();
  bool _isEncode = true;

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _convert() {
    final plugin = Base64CodecPlugin();
    plugin.execute({
      'input': _inputController.text,
      'encode': _isEncode,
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
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('编码')),
              ButtonSegment(value: false, label: Text('解码')),
            ],
            selected: {_isEncode},
            onSelectionChanged: (v) => setState(() => _isEncode = v.first),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TextField(
              controller: _inputController,
              maxLines: null,
              expands: true,
              decoration: InputDecoration(
                labelText: _isEncode ? '输入原文' : '输入Base64',
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _convert,
            icon: const Icon(Icons.swap_horiz),
            label: const Text('转换'),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TextField(
              controller: _outputController,
              maxLines: null,
              expands: true,
              readOnly: true,
              decoration: InputDecoration(
                labelText: _isEncode ? 'Base64结果' : '解码结果',
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
