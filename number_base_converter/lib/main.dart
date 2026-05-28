/// 进制转换工具插件
///
/// 支持二进制、八进制、十进制、十六进制之间的相互转换
library number_base_converter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================================
// 插件接口定义（独立运行时使用）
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

/// 进制转换插件
class NumberBaseConverterPlugin extends ToolPlugin {
  @override
  PluginMetadata get metadata => const PluginMetadata(
    id: 'com.example.number_base_converter',
    name: '进制转换',
    description: '支持二进制、八进制、十进制、十六进制之间的相互转换',
    version: '1.0.0',
    author: 'Toolbox',
    icon: Icons.calculate,
    tags: ['number', 'base', 'binary', 'hex', 'convert'],
    category: 'developer',
  );

  @override
  Future<ToolResult> execute(Map<String, dynamic> params) async {
    try {
      final input = params['input'] as String? ?? '';
      final fromBase = params['fromBase'] as int? ?? 10;

      if (input.isEmpty) {
        return ToolResult.failure('请输入数值');
      }

      // 解析输入
      int decimalValue;
      try {
        decimalValue = int.parse(input, radix: fromBase);
      } catch (e) {
        return ToolResult.failure('输入格式错误，请检查是否为有效的 ${_getBaseName(fromBase)} 数值');
      }

      // 转换为各进制
      final result = {
        'binary': decimalValue.toRadixString(2),
        'octal': decimalValue.toRadixString(8),
        'decimal': decimalValue.toString(),
        'hex': decimalValue.toRadixString(16).toUpperCase(),
        'original': input,
        'fromBase': fromBase,
      };

      return ToolResult.success(result);
    } catch (e) {
      return ToolResult.failure('转换失败: $e');
    }
  }

  String _getBaseName(int base) {
    switch (base) {
      case 2:
        return '二进制';
      case 8:
        return '八进制';
      case 10:
        return '十进制';
      case 16:
        return '十六进制';
      default:
        return '$base 进制';
    }
  }

  @override
  Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
    return NumberBaseConverterUI(onResult: onResult);
  }
}

// ============================================================================
// 插件UI
// ============================================================================

class NumberBaseConverterUI extends StatefulWidget {
  final Function(ToolResult) onResult;

  const NumberBaseConverterUI({super.key, required this.onResult});

  @override
  State<NumberBaseConverterUI> createState() => _NumberBaseConverterUIState();
}

class _NumberBaseConverterUIState extends State<NumberBaseConverterUI> {
  final _inputController = TextEditingController();
  int _selectedBase = 10;
  Map<String, dynamic>? _result;

  final _bases = [
    (2, '二进制', 'BIN', '0-1'),
    (8, '八进制', 'OCT', '0-7'),
    (10, '十进制', 'DEC', '0-9'),
    (16, '十六进制', 'HEX', '0-9, A-F'),
  ];

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    final plugin = NumberBaseConverterPlugin();
    plugin.execute({
      'input': _inputController.text.trim(),
      'fromBase': _selectedBase,
    }).then((result) {
      if (result.success) {
        setState(() => _result = result.data as Map<String, dynamic>);
      }
      widget.onResult(result);
    });
  }

  void _copyToClipboard(String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已复制: $value'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _clear() {
    setState(() {
      _inputController.clear();
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 输入进制选择
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('输入进制', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _bases.map((base) {
                      return ChoiceChip(
                        label: Text('${base.$3} ${base.$2}'),
                        selected: _selectedBase == base.$1,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedBase = base.$1;
                              _result = null;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 输入框
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  decoration: InputDecoration(
                    labelText: '输入数值',
                    hintText: _getHintText(),
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.input),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(_getAllowedPattern())),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: _clear,
                tooltip: '清空',
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 转换按钮
          FilledButton.icon(
            onPressed: _convert,
            icon: const Icon(Icons.swap_horiz),
            label: const Text('转换'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),

          const SizedBox(height: 16),

          // 结果显示
          if (_result != null) ...[
            const Text('转换结果', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  _buildResultCard('二进制 (BIN)', _result!['binary'], 2),
                  _buildResultCard('八进制 (OCT)', _result!['octal'], 8),
                  _buildResultCard('十进制 (DEC)', _result!['decimal'], 10),
                  _buildResultCard('十六进制 (HEX)', _result!['hex'], 16),
                ],
              ),
            ),
          ] else ...[
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calculate, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      '输入数值并点击转换',
                      style: TextStyle(color: Colors.grey[500], fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getHintText() {
    switch (_selectedBase) {
      case 2:
        return '例如: 1010';
      case 8:
        return '例如: 17';
      case 10:
        return '例如: 255';
      case 16:
        return '例如: FF';
      default:
        return '输入数值';
    }
  }

  String _getAllowedPattern() {
    switch (_selectedBase) {
      case 2:
        return r'[0-1]';
      case 8:
        return r'[0-7]';
      case 10:
        return r'[0-9]';
      case 16:
        return r'[0-9a-fA-F]';
      default:
        return r'[0-9]';
    }
  }

  Widget _buildResultCard(String label, String value, int base) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(label),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.copy),
          onPressed: () => _copyToClipboard(value),
          tooltip: '复制',
        ),
        selected: _result!['fromBase'] == base,
      ),
    );
  }
}
