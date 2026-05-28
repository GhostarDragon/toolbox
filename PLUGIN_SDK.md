# 工具箱插件开发SDK

## 快速开始

### 3分钟创建你的第一个插件

#### 1. 创建项目

```bash
mkdir my_plugin && cd my_plugin
```

#### 2. 创建 `plugin.json`

```json
{
  "id": "com.yourname.myplugin",
  "name": "我的插件",
  "description": "这是一个示例插件",
  "version": "1.0.0",
  "author": "Your Name",
  "icon": "star",
  "tags": ["example"],
  "category": "other",
  "entryPoint": "lib/main.dart"
}
```

#### 3. 创建 `lib/main.dart`

```dart
import 'package:flutter/material.dart';

// 实现插件类
class MyPlugin extends ToolPlugin {
  @override
  PluginMetadata get metadata => PluginMetadata(
    id: 'com.yourname.myplugin',
    name: '我的插件',
    description: '这是一个示例插件',
    version: '1.0.0',
    icon: Icons.star,
  );

  @override
  Future<ToolResult> execute(Map<String, dynamic> params) async {
    final input = params['input'] ?? '';
    return ToolResult.success('处理结果: $input');
  }

  @override
  Widget buildUI(BuildContext context, Function(ToolResult) onResult) {
    return MyPluginUI(onResult: onResult);
  }
}

// 实现UI
class MyPluginUI extends StatefulWidget {
  final Function(ToolResult) onResult;
  const MyPluginUI({required this.onResult});
  
  @override
  State<MyPluginUI> createState() => _MyPluginUIState();
}

class _MyPluginUIState extends State<MyPluginUI> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(labelText: '输入'),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final result = MyPlugin().execute({'input': _controller.text});
              result.then((r) => widget.onResult(r));
            },
            child: Text('执行'),
          ),
        ],
      ),
    );
  }
}
```

#### 4. 发布到Git

```bash
git init
git add .
git commit -m "Initial release"
git remote add origin https://github.com/yourname/my_plugin.git
git push -u origin main
```

#### 5. 安装到工具箱

1. 打开工具箱 → 设置 → 插件管理 → 安装插件
2. 输入: `https://github.com/yourname/my_plugin.git`
3. 点击安装
4. 重启应用

---

## 插件接口

### ToolPlugin (必须实现)

```dart
abstract class ToolPlugin {
  // 元数据
  PluginMetadata get metadata;
  
  // 执行逻辑
  Future<ToolResult> execute(Map<String, dynamic> params);
  
  // UI界面
  Widget buildUI(BuildContext context, Function(ToolResult) onResult);
  
  // 可选: 初始化
  Future<void> initialize(PluginContext context) async {}
  
  // 可选: 清理
  Future<void> dispose() async {}
}
```

### PluginMetadata (元数据)

```dart
PluginMetadata({
  required String id,           // 唯一ID
  required String name,         // 显示名称
  required String description,  // 描述
  required String version,      // 版本号
  String author,                // 作者
  required IconData icon,       // 图标
  List<String> tags,            // 标签
  String category,              // 分类
})
```

### ToolResult (执行结果)

```dart
ToolResult.success(dynamic data)    // 成功
ToolResult.failure(String error)    // 失败
```

---

## 分类列表

| 分类 | 说明 | 示例 |
|------|------|------|
| developer | 开发工具 | JSON格式化、Base64 |
| text | 文本处理 | 大小写转换、字数统计 |
| data | 数据工具 | 时间戳转换、进制转换 |
| image | 图片工具 | 图片压缩、格式转换 |
| system | 系统工具 | 文件管理、剪贴板 |
| network | 网络工具 | HTTP测试、Ping |
| other | 其他 | 未分类工具 |

---

## 示例插件

参考 `example_plugin/` 目录，包含完整的插件示例。

---

## 常见问题

**Q: 插件如何访问剪贴板？**

A: 通过 PluginContext:

```dart
final content = await context.getClipboard();
await context.setClipboard('新内容');
```

**Q: 插件如何显示消息？**

A: 通过 PluginContext:

```dart
context.showMessage('操作成功');
context.showMessage('错误', isError: true);
```

**Q: 插件如何保存设置？**

A: 使用 SharedPreferences:

```dart
final prefs = await SharedPreferences.getInstance();
await prefs.setString('key', 'value');
```

---

## 贡献

欢迎提交插件到 [插件市场](https://github.com/yourname/toolbox-plugins)！
