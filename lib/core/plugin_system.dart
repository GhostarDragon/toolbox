/// 工具箱插件系统核心接口
///
/// 插件开发指南：
/// 1. 创建独立的Flutter包
/// 2. 实现 ToolPlugin 接口
/// 3. 通过 git 或本地路径安装到工具箱
library toolbox_plugin;

import 'package:flutter/material.dart';

/// 插件类型枚举
enum PluginType {
  builtin,    // 内置插件
  local,      // 本地插件
  git,        // Git仓库插件
  pub,        // pub.dev插件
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
///
/// 定义插件的基本信息，用于展示和管理
class PluginMetadata {
  /// 唯一标识符，建议使用反向域名格式 (如 com.example.myplugin)
  final String id;

  /// 显示名称
  final String name;

  /// 功能描述
  final String description;

  /// 版本号 (语义化版本)
  final String version;

  /// 作者名称
  final String author;

  /// 作者联系邮箱
  final String? email;

  /// 项目主页
  final String? homepage;

  /// 插件图标
  final IconData icon;

  /// 分类标签
  final List<String> tags;

  /// 插件类型
  final PluginType type;

  /// 插件分类
  final PluginCategory category;

  /// 最低工具箱版本要求
  final String? minAppVersion;

  /// 插件依赖的其他插件ID列表
  final List<String> dependencies;

  const PluginMetadata({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    this.author = 'Unknown',
    this.email,
    this.homepage,
    required this.icon,
    this.tags = const [],
    this.type = PluginType.local,
    this.category = PluginCategory.other,
    this.minAppVersion,
    this.dependencies = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'version': version,
    'author': author,
    'email': email,
    'homepage': homepage,
    'tags': tags,
    'type': type.name,
    'category': category.name,
    'minAppVersion': minAppVersion,
    'dependencies': dependencies,
  };
}

/// 插件执行结果
class ToolResult {
  /// 是否执行成功
  final bool success;

  /// 返回数据
  final dynamic data;

  /// 错误信息 (失败时)
  final String? error;

  /// 执行耗时 (毫秒)
  final int? duration;

  const ToolResult({
    required this.success,
    this.data,
    this.error,
    this.duration,
  });

  factory ToolResult.success(dynamic data, {int? duration}) {
    return ToolResult(success: true, data: data, duration: duration);
  }

  factory ToolResult.failure(String error, {int? duration}) {
    return ToolResult(success: false, error: error, duration: duration);
  }
}

/// 插件上下文 - 提供宿主环境能力
///
/// 插件通过此接口与宿主应用交互
abstract class PluginContext {
  /// 显示消息提示
  void showMessage(String message, {bool isError = false});

  /// 显示确认对话框
  Future<bool> showConfirm(String title, String message);

  /// 读取剪贴板内容
  Future<String?> getClipboard();

  /// 写入剪贴板
  Future<void> setClipboard(String content);

  /// 获取应用文档目录
  Future<String> getAppDirectory();

  /// 刷新UI
  void refreshUI();
}

/// 工具插件接口
///
/// 所有工具箱插件必须实现此接口
///
/// 示例:
/// ```dart
/// class MyPlugin extends ToolPlugin {
///   @override
///   PluginMetadata get metadata => PluginMetadata(
///     id: 'com.example.myplugin',
///     name: '我的插件',
///     description: '一个示例插件',
///     version: '1.0.0',
///     icon: Icons.star,
///   );
///
///   @override
///   Future<void> initialize(PluginContext context) async {
///     // 初始化逻辑
///   }
///
///   @override
///   Future<ToolResult> execute(Map<String, dynamic> params) async {
///     // 执行逻辑
///     return ToolResult.success('Hello!');
///   }
///
///   @override
///   Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
///     // 构建UI
///     return Text('My Plugin UI');
///   }
/// }
/// ```
abstract class ToolPlugin {
  /// 插件元数据
  PluginMetadata get metadata;

  /// 初始化插件
  ///
  /// 在插件注册时调用，用于执行一次性初始化逻辑
  Future<void> initialize(PluginContext context) async {}

  /// 执行工具功能
  ///
  /// [params] 输入参数，由UI层传递
  /// 返回 ToolResult 表示执行结果
  Future<ToolResult> execute(Map<String, dynamic> params);

  /// 构建插件UI界面
  ///
  /// [context] Flutter BuildContext
  /// [onResult] 执行完成后的回调
  Widget buildUI(BuildContext context, Function(ToolResult) onResult);

  /// 清理资源
  ///
  /// 在插件注销时调用，用于释放资源
  Future<void> dispose() async {}

  /// (可选) 构建插件设置界面
  Widget? buildSettings(BuildContext context) => null;

  /// (可选) 获取插件帮助信息
  String? get helpText => null;
}

/// 插件清单文件名
const String pluginManifestFile = 'plugin.json';

/// 插件清单格式
///
/// 外部插件必须包含此文件
///
/// 示例 plugin.json:
/// ```json
/// {
///   "id": "com.example.myplugin",
///   "name": "我的插件",
///   "description": "一个示例插件",
///   "version": "1.0.0",
///   "author": "Your Name",
///   "email": "your@email.com",
///   "homepage": "https://github.com/yourname/myplugin",
///   "icon": "star",
///   "tags": ["example", "demo"],
///   "category": "other",
///   "minAppVersion": "1.0.0",
///   "dependencies": [],
///   "entryPoint": "lib/my_plugin.dart"
/// }
/// ```
