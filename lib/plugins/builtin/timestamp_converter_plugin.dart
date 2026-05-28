import 'package:flutter/material.dart';
import '../../core/plugin_interface.dart';

class TimestampConverterPlugin extends ToolPlugin {
  @override
  PluginMetadata get metadata => const PluginMetadata(
        id: 'timestamp_converter',
        name: '时间戳转换',
        description: 'Unix时间戳与日期时间互转',
        version: '1.0.0',
        author: 'Toolbox',
        icon: Icons.access_time,
        tags: ['时间戳', 'unix', '日期', '时间'],
        category: PluginCategory.data,
      );

  @override
  Future<ToolResult> execute(Map<String, dynamic> params) async {
    final mode = params['mode'] as String? ?? 'toDate';

    try {
      if (mode == 'toDate') {
        final input = params['input'] as String? ?? '';
        final timestamp = int.tryParse(input);
        if (timestamp == null) {
          return ToolResult.failure('请输入有效的时间戳数字');
        }

        // 自动检测秒级还是毫秒级
        // 10位 = 秒级, 13位 = 毫秒级
        DateTime date;
        bool isMilliseconds = input.length >= 13;
        if (isMilliseconds) {
          date = DateTime.fromMillisecondsSinceEpoch(timestamp);
        } else {
          date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
        }

        // 格式化输出
        String formatted;
        if (isMilliseconds) {
          formatted =
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
              '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}.${date.millisecond.toString().padLeft(3, '0')}';
        } else {
          formatted =
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
              '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
        }
        return ToolResult.success(formatted);
      } else {
        final input = params['input'] as String? ?? '';
        if (input.isEmpty) {
          return ToolResult.failure('请输入日期时间');
        }
        final date = DateTime.parse(input);
        final timestamp = date.millisecondsSinceEpoch ~/ 1000;
        return ToolResult.success(timestamp.toString());
      }
    } catch (e) {
      return ToolResult.failure('转换失败: $e');
    }
  }

  @override
  Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
    return _TimestampConverterUI(onResult: onResult);
  }
}

class _TimestampConverterUI extends StatefulWidget {
  final Function(ToolResult) onResult;

  const _TimestampConverterUI({required this.onResult});

  @override
  State<_TimestampConverterUI> createState() => _TimestampConverterUIState();
}

class _TimestampConverterUIState extends State<_TimestampConverterUI> {
  final _inputController = TextEditingController();
  final _outputController = TextEditingController();
  bool _isToDate = true;

  @override
  void initState() {
    super.initState();
    // 默认显示当前时间戳
    _inputController.text =
        (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _convert() {
    final plugin = TimestampConverterPlugin();
    plugin.execute({
      'input': _inputController.text,
      'mode': _isToDate ? 'toDate' : 'toTimestamp',
    }).then((result) {
      if (result.success) {
        _outputController.text = result.data as String;
      }
      widget.onResult(result);
    });
  }

  void _useCurrentTimestamp({required bool isMilliseconds}) {
    final now = DateTime.now();
    final timestamp = isMilliseconds
        ? now.millisecondsSinceEpoch
        : now.millisecondsSinceEpoch ~/ 1000;

    setState(() {
      _inputController.text = timestamp.toString();
      _isToDate = true;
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
              ButtonSegment(value: true, label: Text('时间戳→日期')),
              ButtonSegment(value: false, label: Text('日期→时间戳')),
            ],
            selected: {_isToDate},
            onSelectionChanged: (v) {
              setState(() {
                _isToDate = v.first;
                _inputController.clear();
                _outputController.clear();
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _inputController,
            decoration: InputDecoration(
              labelText: _isToDate ? '输入Unix时间戳' : '输入日期时间',
              hintText: _isToDate ? '例如: 1700000000' : '例如: 2024-01-01 12:00:00',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => _useCurrentTimestamp(isMilliseconds: false),
                icon: const Icon(Icons.update),
                label: const Text('当前(秒)'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _useCurrentTimestamp(isMilliseconds: true),
                icon: const Icon(Icons.update),
                label: const Text('当前(毫秒)'),
              ),
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: _convert,
                icon: const Icon(Icons.swap_horiz),
                label: const Text('转换'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _outputController,
            readOnly: true,
            decoration: InputDecoration(
              labelText: _isToDate ? '日期时间' : 'Unix时间戳',
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
