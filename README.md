# Toolbox

基于 Flutter 的插件化工具箱应用，支持多平台部署。

## 功能特性

- **插件化架构** - 每个工具作为独立插件，支持热加载/卸载
- **跨平台支持** - Windows、Mac、Linux、Android、Web
- **内置工具** - JSON格式化、Base64编解码、时间戳转换
- **外部插件** - 支持从本地 ZIP 包安装外部插件
- **主题切换** - 浅色/深色模式，跟随系统设置
- **插件管理** - 查看、启用、禁用、卸载插件

## 内置工具

| 工具 | 说明 |
|------|------|
| JSON 格式化 | JSON 格式化与压缩 |
| Base64 编解码 | Base64 编码与解码 |
| 时间戳转换 | Unix 时间戳与日期互转 |

## 快速开始

### 环境要求

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0

### 运行项目

```bash
# 克隆项目
git clone https://github.com/GhostarDragon/toolbox.git
cd toolbox

# 安装依赖
flutter pub get

# 运行 (选择目标平台)
flutter run -d chrome      # Web
flutter run -d windows     # Windows
flutter run -d macos       # Mac
flutter run -d linux       # Linux
```

## 插件开发

### 插件目录结构

```
my_plugin/
├── plugin.json          # 插件配置文件
├── lib/
│   └── main.dart        # 插件代码（可选）
└── assets/              # 资源文件（可选）
```

### plugin.json 示例

```json
{
  "id": "com.example.my_plugin",
  "name": "我的插件",
  "description": "插件描述",
  "version": "1.0.0",
  "author": "作者名",
  "type": "converter",
  "icon": "extension",
  "tags": ["tag1", "tag2"],
  "category": "developer",
  "fields": [
    {
      "id": "input",
      "label": "输入",
      "hint": "请输入内容",
      "maxLines": 3
    }
  ],
  "logic": {
    "operation": "uppercase"
  }
}
```

### 支持的插件类型

| 类型 | 说明 |
|------|------|
| `converter` | 数据转换器 |
| `formatter` | 格式化工具 |
| `generator` | 生成器 |
| `calculator` | 计算器 |

### 支持的分类

| 分类 | 说明 |
|------|------|
| `developer` | 开发工具 |
| `text` | 文本处理 |
| `data` | 数据工具 |
| `image` | 图片工具 |
| `system` | 系统工具 |
| `network` | 网络工具 |
| `other` | 其他 |

### 安装外部插件

1. 将插件打包为 ZIP 文件
2. 在应用中进入 设置 > 从本地安装插件
3. 选择 ZIP 文件
4. 插件自动安装并热加载

## 项目结构

```
toolbox/
├── lib/
│   ├── core/                    # 核心模块
│   │   ├── plugin_interface.dart    # 插件接口定义
│   │   ├── plugin_manager.dart      # 插件管理器
│   │   └── config_plugin.dart       # 配置驱动插件
│   ├── plugins/                 # 内置插件
│   │   └── builtin/
│   │       ├── json_formatter/      # JSON格式化
│   │       ├── base64_codec/        # Base64编解码
│   │       └── timestamp_converter/ # 时间戳转换
│   ├── ui/                      # 界面模块
│   │   ├── home/                    # 主页
│   │   ├── plugin_detail/           # 插件详情
│   │   └── settings/                # 设置页
│   └── main.dart                # 入口文件
├── example_plugin/              # 示例插件
├── docs/                        # 文档
│   └── plugin_development_guide.md
├── PLUGIN_SDK.md                # 插件SDK文档
└── pubspec.yaml
```

## 技术栈

- **框架**: Flutter
- **状态管理**: Provider
- **本地存储**: SharedPreferences
- **文件操作**: Path Provider
- **ZIP处理**: Archive

## 相关文档

- [插件开发指南](docs/plugin_development_guide.md)
- [插件SDK文档](PLUGIN_SDK.md)

## 许可证

MIT License
