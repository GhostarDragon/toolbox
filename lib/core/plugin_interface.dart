import 'package:flutter/material.dart';

/// 插件类型枚举
enum PluginType {
  builtin,    // 内置插件
  extension,  // 扩展插件
  remote,     // 远程插件
}

/// 插件分类枚举
enum PluginCategory {
  developer,  // 开发工具
  text,       // 文本处理
  data,       // 数据工具
  image,      // 图片工具
  system,     // 系统工具
  network,    // 网络工具
  other,      // 其他
}

/// 插件元数据
class PluginMetadata {
  final String id;           // 唯一标识
  final String name;         // 显示名称
  final String description;  // 描述
  final String version;      // 版本号
  final String author;       // 作者
  final IconData icon;       // 图标
  final List<String> tags;   // 标签，用于分类和搜索
  final PluginType type;     // 插件类型
  final PluginCategory category; // 插件分类

  const PluginMetadata({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    this.author = 'Unknown',
    required this.icon,
    this.tags = const [],
    this.type = PluginType.builtin,
    this.category = PluginCategory.other,
  });
}

/// 插件执行结果
class ToolResult {
  final bool success;
  final dynamic data;
  final String? error;

  const ToolResult({
    required this.success,
    this.data,
    this.error,
  });

  factory ToolResult.success(dynamic data) {
    return ToolResult(success: true, data: data);
  }

  factory ToolResult.failure(String error) {
    return ToolResult(success: false, error: error);
  }
}

/// 插件上下文 - 提供宿主环境能力
class PluginContext {
  final Function(String message)? showMessage;
  final Function()? refreshUI;

  const PluginContext({
    this.showMessage,
    this.refreshUI,
  });
}

/// 插件基类 - 所有工具插件必须实现此接口
abstract class ToolPlugin {
  /// 插件元数据
  PluginMetadata get metadata;

  /// 初始化插件
  Future<void> initialize(PluginContext context) async {}

  /// 执行工具功能
  Future<ToolResult> execute(Map<String, dynamic> params);

  /// 构建插件UI界面
  Widget buildUI(BuildContext context, Function(ToolResult) onResult);

  /// 清理资源
  Future<void> dispose() async {}

  /// (可选) 插件设置界面
  Widget? buildSettings(BuildContext context) => null;
}
