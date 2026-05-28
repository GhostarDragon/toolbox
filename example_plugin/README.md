# 示例工具箱插件

这是一个工具箱插件开发示例，可以作为模板使用。

## 功能

- 示例工具：将文本转换为大写
- 包含完整的插件结构
- 支持独立运行和测试

## 安装

### 从 Git 安装

在工具箱中：
1. 打开 设置 → 插件管理 → 安装插件
2. 输入仓库地址：`https://github.com/yourname/example_toolbox_plugin`
3. 点击安装

### 本地安装

将此文件夹复制到工具箱的 `plugins/` 目录下。

## 开发

```bash
# 安装依赖
flutter pub get

# 运行测试
flutter test
```

## 文件结构

```
example_plugin/
├── lib/
│   └── example_plugin.dart    # 插件实现
├── plugin.json                # 插件清单
├── pubspec.yaml               # 包配置
└── README.md                  # 说明文档
```

## 许可证

MIT License
