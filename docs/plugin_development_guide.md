# 工具箱插件开发指南

## 目录

1. [概述](#概述)
2. [快速开始](#快速开始)
3. [插件结构](#插件结构)
4. [接口详解](#接口详解)
5. [UI开发](#ui开发)
6. [打包发布](#打包发布)
7. [最佳实践](#最佳实践)
8. [API参考](#api参考)

---

## 概述

工具箱采用插件化架构，所有工具都是独立的插件。开发者可以：

- 创建自定义工具插件
- 发布到 Git 仓库供他人安装
- 使用标准化接口与宿主应用交互

### 技术栈

- **语言**: Dart
- **框架**: Flutter
- **最低SDK**: Dart 3.0+
- **最低Flutter**: 3.10+

---

## 快速开始

### 1. 创建插件项目

```bash
# 创建Flutter包
flutter create --template=package my_toolbox_plugin

# 进入项目目录
cd my_toolbox_plugin
```

### 2. 添加依赖

编辑 `pubspec.yaml`:

```yaml
name: my_toolbox_plugin
description: A toolbox plugin for doing awesome things.
version: 1.0.0

environment:
  sdk: '>=3.0.0 <4.0.0'
  flutter: '>=3.10.0'

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_test:
    sdk: flutter
```

### 3. 实现插件

创建 `lib/my_toolbox_plugin.dart`:

```dart
import 'package:flutter/material.dart';

// 导入插件接口（实际开发时从工具箱SDK导入）
// 这里为了独立运行，复制接口定义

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

/// 我的工具插件
class MyToolPlugin extends ToolPlugin {
  @override
  PluginMetadata get metadata => const PluginMetadata(
    id: 'com.example.my_tool',
    name: '我的工具',
    description: '一个示例工具插件',
    version: '1.0.0',
    author: 'Your Name',
    icon: Icons.star,
    tags: ['example', 'demo'],
    category: 'other',
  );

  @override
  Future<ToolResult> execute(Map<String, dynamic> params) async {
    final input = params['input'] as String? ?? '';
    
    // 实现你的工具逻辑
    final result = input.toUpperCase();
    
    return ToolResult.success(result);
  }

  @override
  Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
    return _MyToolUI(onResult: onResult);
  }
}

class _MyToolUI extends StatefulWidget {
  final Function(ToolResult) onResult;
  
  const _MyToolUI({required this.onResult});
  
  @override
  State<_MyToolUI> createState() => _MyToolUIState();
}

class _MyToolUIState extends State<_MyToolUI> {
  final _inputController = TextEditingController();
  final _outputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _execute() {
    final plugin = MyToolPlugin();
    plugin.execute({'input': _inputController.text}).then((result) {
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
          TextField(
            controller: _inputController,
            decoration: const InputDecoration(
              labelText: '输入',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _execute,
            child: const Text('执行'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _outputController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: '输出',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
```

### 4. 创建清单文件

创建 `plugin.json`:

```json
{
  "id": "com.example.my_tool",
  "name": "我的工具",
  "description": "一个示例工具插件",
  "version": "1.0.0",
  "author": "Your Name",
  "email": "your@email.com",
  "homepage": "https://github.com/yourname/my_toolbox_plugin",
  "icon": "star",
  "tags": ["example", "demo"],
  "category": "other",
  "minAppVersion": "1.0.0",
  "dependencies": [],
  "entryPoint": "lib/my_toolbox_plugin.dart"
}
```

---

## 插件结构

```
my_toolbox_plugin/
├── lib/
│   ├── my_toolbox_plugin.dart      # 主入口文件
│   ├── src/
│   │   ├── my_tool.dart            # 工具实现
│   │   └── ui/
│   │       └── my_tool_ui.dart     # UI组件
│   └── toolbox_plugin.dart         # 插件接口定义（可选）
├── test/                           # 测试文件
├── plugin.json                     # 插件清单
├── pubspec.yaml                    # 包配置
└── README.md                       # 说明文档
```

---

## 接口详解

### PluginMetadata

插件元数据，用于展示和管理。

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | String | 是 | 唯一标识，建议反向域名格式 |
| name | String | 是 | 显示名称 |
| description | String | 是 | 功能描述 |
| version | String | 是 | 语义化版本号 |
| author | String | 否 | 作者名称 |
| email | String | 否 | 联系邮箱 |
| homepage | String | 否 | 项目主页 |
| icon | IconData | 是 | 图标 |
| tags | List\<String\> | 否 | 分类标签 |
| category | String | 否 | 分类 |
| minAppVersion | String | 否 | 最低应用版本 |
| dependencies | List\<String\> | 否 | 依赖的其他插件 |

### ToolResult

执行结果。

| 字段 | 类型 | 说明 |
|------|------|------|
| success | bool | 是否成功 |
| data | dynamic | 返回数据 |
| error | String? | 错误信息 |
| duration | int? | 执行耗时(毫秒) |

### ToolPlugin

插件基类。

```dart
abstract class ToolPlugin {
  // 必须实现
  PluginMetadata get metadata;
  Future<ToolResult> execute(Map<String, dynamic> params);
  Widget buildUI(BuildContext context, Function(ToolResult) onResult);
  
  // 可选实现
  Future<void> initialize(PluginContext context) async {}
  Future<void> dispose() async {}
  Widget? buildSettings(BuildContext context) => null;
  String? get helpText => null;
}
```

### PluginContext

宿主环境接口。

```dart
abstract class PluginContext {
  void showMessage(String message, {bool isError = false});
  Future<bool> showConfirm(String title, String message);
  Future<String?> getClipboard();
  Future<void> setClipboard(String content);
  Future<String> getAppDirectory();
  void refreshUI();
}
```

---

## UI开发

### 基本结构

```dart
class MyToolUI extends StatefulWidget {
  final Function(ToolResult) onResult;
  
  const MyToolUI({required this.onResult});
  
  @override
  State<MyToolUI> createState() => _MyToolUIState();
}

class _MyToolUIState extends State<MyToolUI> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 输入区
          TextField(...),
          
          // 操作区
          Row(
            children: [
              ElevatedButton(...),
            ],
          ),
          
          // 输出区
          Expanded(
            child: TextField(...),
          ),
        ],
      ),
    );
  }
}
```

### 响应结果

通过 `onResult` 回调通知宿主应用执行结果：

```dart
void _execute() {
  // 执行逻辑
  final result = doSomething();
  
  // 通知结果
  widget.onResult(result);
}
```

### 主题适配

使用 `Theme.of(context)` 获取当前主题：

```dart
Text(
  'Hello',
  style: Theme.of(context).textTheme.titleLarge,
  color: Theme.of(context).colorScheme.primary,
)
```

---

## 打包发布

### 1. 准备工作

- 确保 `plugin.json` 完整
- 编写 README.md
- 添加测试用例

### 2. 发布到 Git

```bash
# 初始化 Git 仓库
git init
git add .
git commit -m "Initial release"

# 推送到 GitHub
git remote add origin https://github.com/yourname/my_toolbox_plugin.git
git push -u origin main

# 创建版本标签
git tag v1.0.0
git push --tags
```

### 3. 安装插件

用户在工具箱中安装：

1. 打开 设置 → 插件管理 → 安装插件
2. 输入 Git 仓库地址
3. 点击安装

---

## 最佳实践

### 1. 命名规范

- 插件ID: `com.company.plugin_name`
- 包名: `my_toolbox_plugin`
- 类名: `MyToolPlugin`

### 2. 错误处理

```dart
@override
Future<ToolResult> execute(Map<String, dynamic> params) async {
  try {
    final input = params['input'] as String?;
    if (input == null || input.isEmpty) {
      return ToolResult.failure('输入不能为空');
    }
    
    // 业务逻辑
    final result = processInput(input);
    
    return ToolResult.success(result);
  } catch (e) {
    return ToolResult.failure('执行失败: $e');
  }
}
```

### 3. 性能优化

- 避免在 `execute` 中执行耗时操作
- 使用 `compute` 处理大数据
- 及时释放资源

### 4. 测试

```dart
// test/my_tool_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:my_toolbox_plugin/my_toolbox_plugin.dart';

void main() {
  test('execute returns correct result', () async {
    final plugin = MyToolPlugin();
    final result = await plugin.execute({'input': 'hello'});
    
    expect(result.success, true);
    expect(result.data, 'HELLO');
  });
}
```

---

## API参考

### 常用图标

```dart
Icons.data_object      // JSON/数据
Icons.code             // 代码
Icons.text_fields      // 文本
Icons.image            // 图片
Icons.calculate        // 计算
Icons.transform        // 转换
Icons.compare          // 对比
Icons.compress         // 压缩
Icons.lock             // 加密
Icons.link             // 链接
Icons.palette          // 颜色
Icons.access_time      // 时间
```

### 分类列表

| 分类 | 值 | 说明 |
|------|-----|------|
| developer | 开发工具 | 代码、编译、调试相关 |
| text | 文本处理 | 文本转换、格式化 |
| data | 数据工具 | JSON、CSV、XML等 |
| image | 图片工具 | 图片处理、转换 |
| system | 系统工具 | 文件、系统相关 |
| network | 网络工具 | HTTP、网络测试 |
| other | 其他 | 未分类 |

---

## 示例插件

参考工具箱内置插件：

- `json_formatter_plugin.dart` - JSON格式化
- `base64_codec_plugin.dart` - Base64编解码
- `timestamp_converter_plugin.dart` - 时间戳转换

---

## 常见问题

### Q: 插件如何访问剪贴板？

```dart
final context = getPluginContext();
final content = await context.getClipboard();
```

### Q: 插件如何显示提示？

```dart
context.showMessage('操作成功');
context.showMessage('发生错误', isError: true);
```

### Q: 插件如何保存配置？

使用 `shared_preferences` 或文件系统：

```dart
final prefs = await SharedPreferences.getInstance();
await prefs.setString('my_key', 'my_value');
```

---

## 联系方式

- 邮箱: ghostardragon@hotmail.com
