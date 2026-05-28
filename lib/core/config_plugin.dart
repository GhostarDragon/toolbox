import 'package:flutter/material.dart';
import 'plugin_interface.dart';

/// 配置驱动插件 - 通过JSON配置定义插件行为
///
/// 支持的插件类型：
/// - converter: 数据转换器
/// - formatter: 格式化工具
/// - generator: 生成器
/// - calculator: 计算器
class ConfigPlugin extends ToolPlugin {
  final Map<String, dynamic> _config;
  final String _pluginPath;

  ConfigPlugin(this._config, this._pluginPath);

  @override
  PluginMetadata get metadata => PluginMetadata(
    id: _config['id'] ?? 'unknown',
    name: _config['name'] ?? 'Unknown Plugin',
    description: _config['description'] ?? '',
    version: _config['version'] ?? '1.0.0',
    author: _config['author'] ?? 'Unknown',
    icon: _getIcon(_config['icon'] ?? 'extension'),
    tags: List<String>.from(_config['tags'] ?? []),
    type: PluginType.extension,  // 外部安装的插件
    category: _getCategory(_config['category'] ?? 'other'),
  );

  @override
  Future<ToolResult> execute(Map<String, dynamic> params) async {
    try {
      final type = _config['type'] ?? 'converter';
      final logic = _config['logic'] ?? {};

      switch (type) {
        case 'converter':
          return _executeConverter(params, logic);
        case 'formatter':
          return _executeFormatter(params, logic);
        case 'generator':
          return _executeGenerator(params, logic);
        case 'calculator':
          return _executeCalculator(params, logic);
        default:
          return ToolResult.failure('不支持的插件类型: $type');
      }
    } catch (e) {
      return ToolResult.failure('执行失败: $e');
    }
  }

  ToolResult _executeConverter(Map<String, dynamic> params, Map<String, dynamic> logic) {
    final input = params['input']?.toString() ?? '';
    final operation = logic['operation'] ?? 'uppercase';

    String result;
    switch (operation) {
      case 'uppercase':
        result = input.toUpperCase();
        break;
      case 'lowercase':
        result = input.toLowerCase();
        break;
      case 'reverse':
        result = input.split('').reversed.join();
        break;
      case 'trim':
        result = input.trim();
        break;
      case 'base64_encode':
        // 简化的base64
        result = 'base64:$input';
        break;
      case 'base64_decode':
        result = input.replaceFirst('base64:', '');
        break;
      case 'number_base':
        return _convertNumberBase(input, logic);
      default:
        result = input;
    }

    return ToolResult.success(result);
  }

  ToolResult _convertNumberBase(String input, Map<String, dynamic> logic) {
    final fromBase = logic['fromBase'] ?? 10;
    final toBase = logic['toBase'] ?? 10;

    try {
      final decimal = int.parse(input, radix: fromBase);
      final result = decimal.toRadixString(toBase);
      return ToolResult.success({
        'binary': decimal.toRadixString(2),
        'octal': decimal.toRadixString(8),
        'decimal': decimal.toString(),
        'hex': decimal.toRadixString(16).toUpperCase(),
      });
    } catch (e) {
      return ToolResult.failure('进制转换失败: $e');
    }
  }

  ToolResult _executeFormatter(Map<String, dynamic> params, Map<String, dynamic> logic) {
    final input = params['input']?.toString() ?? '';
    final format = logic['format'] ?? 'none';

    String result;
    switch (format) {
      case 'json_pretty':
        result = _prettyJson(input);
        break;
      case 'json_minify':
        result = _minifyJson(input);
        break;
      case 'xml_format':
        result = input; // 简化
        break;
      default:
        result = input;
    }

    return ToolResult.success(result);
  }

  String _prettyJson(String input) {
    try {
      // 简化的JSON格式化
      final buffer = StringBuffer();
      int indent = 0;
      for (var i = 0; i < input.length; i++) {
        final char = input[i];
        if (char == '{' || char == '[') {
          buffer.write(char);
          buffer.write('\n');
          indent++;
          buffer.write('  ' * indent);
        } else if (char == '}' || char == ']') {
          buffer.write('\n');
          indent--;
          buffer.write('  ' * indent);
          buffer.write(char);
        } else if (char == ',') {
          buffer.write(char);
          buffer.write('\n');
          buffer.write('  ' * indent);
        } else {
          buffer.write(char);
        }
      }
      return buffer.toString();
    } catch (e) {
      return input;
    }
  }

  String _minifyJson(String input) {
    return input.replaceAll(RegExp(r'\s+'), '');
  }

  ToolResult _executeGenerator(Map<String, dynamic> params, Map<String, dynamic> logic) {
    final type = logic['generatorType'] ?? 'uuid';

    String result;
    switch (type) {
      case 'uuid':
        result = 'uuid-${DateTime.now().millisecondsSinceEpoch}';
        break;
      case 'timestamp':
        result = DateTime.now().millisecondsSinceEpoch.toString();
        break;
      case 'random':
        final length = logic['length'] ?? 8;
        result = List.generate(length, (_) => 'abcdefghijklmnopqrstuvwxyz0123456789'[
          DateTime.now().microsecondsSinceEpoch % 36
        ]).join();
        break;
      default:
        result = 'unknown';
    }

    return ToolResult.success(result);
  }

  ToolResult _executeCalculator(Map<String, dynamic> params, Map<String, dynamic> logic) {
    final expression = params['input']?.toString() ?? '';

    try {
      // 简单的计算支持
      final result = _evaluateExpression(expression);
      return ToolResult.success(result.toString());
    } catch (e) {
      return ToolResult.failure('计算失败: $e');
    }
  }

  double _evaluateExpression(String expr) {
    // 简化版计算，只支持基本运算
    expr = expr.replaceAll(' ', '');
    if (expr.contains('+')) {
      final parts = expr.split('+');
      return double.parse(parts[0]) + double.parse(parts[1]);
    } else if (expr.contains('-')) {
      final parts = expr.split('-');
      return double.parse(parts[0]) - double.parse(parts[1]);
    } else if (expr.contains('*')) {
      final parts = expr.split('*');
      return double.parse(parts[0]) * double.parse(parts[1]);
    } else if (expr.contains('/')) {
      final parts = expr.split('/');
      return double.parse(parts[0]) / double.parse(parts[1]);
    }
    return double.parse(expr);
  }

  @override
  Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
    final fields = _config['fields'] as List<dynamic>? ?? [];
    return _ConfigPluginUI(
      config: _config,
      fields: fields,
      onExecute: (params) async {
        final result = await execute(params);
        onResult(result);
        return result;
      },
    );
  }

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'calculate': return Icons.calculate;
      case 'code': return Icons.code;
      case 'text_fields': return Icons.text_fields;
      case 'data_object': return Icons.data_object;
      case 'transform': return Icons.transform;
      case 'compare': return Icons.compare;
      case 'compress': return Icons.compress;
      case 'lock': return Icons.lock;
      case 'link': return Icons.link;
      case 'palette': return Icons.palette;
      case 'access_time': return Icons.access_time;
      case 'star': return Icons.star;
      default: return Icons.extension;
    }
  }

  PluginCategory _getCategory(String category) {
    switch (category) {
      case 'developer': return PluginCategory.developer;
      case 'text': return PluginCategory.text;
      case 'data': return PluginCategory.data;
      case 'image': return PluginCategory.image;
      case 'system': return PluginCategory.system;
      case 'network': return PluginCategory.network;
      default: return PluginCategory.other;
    }
  }
}

/// 配置驱动插件UI
class _ConfigPluginUI extends StatefulWidget {
  final Map<String, dynamic> config;
  final List<dynamic> fields;
  final Future<ToolResult> Function(Map<String, dynamic>) onExecute;

  const _ConfigPluginUI({
    required this.config,
    required this.fields,
    required this.onExecute,
  });

  @override
  State<_ConfigPluginUI> createState() => _ConfigPluginUIState();
}

class _ConfigPluginUIState extends State<_ConfigPluginUI> {
  final Map<String, TextEditingController> _controllers = {};
  String _output = '';
  bool _isExecuting = false;

  @override
  void initState() {
    super.initState();
    for (final field in widget.fields) {
      final id = field['id'] ?? '';
      if (id.isNotEmpty) {
        _controllers[id] = TextEditingController();
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _execute() async {
    setState(() => _isExecuting = true);

    final params = <String, dynamic>{};
    for (final field in widget.fields) {
      final id = field['id'] ?? '';
      if (id.isNotEmpty && _controllers.containsKey(id)) {
        params[id] = _controllers[id]!.text;
      }
    }

    final result = await widget.onExecute(params);

    setState(() {
      _isExecuting = false;
      if (result.success) {
        _output = result.data?.toString() ?? '';
      } else {
        _output = '错误: ${result.error}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 输入字段
          ...widget.fields.map((field) => _buildField(field)),

          const SizedBox(height: 16),

          // 执行按钮
          FilledButton.icon(
            onPressed: _isExecuting ? null : _execute,
            icon: _isExecuting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.play_arrow),
            label: Text(_isExecuting ? '执行中...' : '执行'),
          ),

          const SizedBox(height: 16),

          // 输出
          if (_output.isNotEmpty) ...[
            const Text('输出结果:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(_output),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildField(Map<String, dynamic> field) {
    final id = field['id'] ?? '';
    final label = field['label'] ?? '';
    final hint = field['hint'] ?? '';
    final type = field['type'] ?? 'text';
    final maxLines = field['maxLines'] ?? 1;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _controllers[id],
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
