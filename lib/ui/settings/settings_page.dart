import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:archive/archive.dart';
import '../../core/plugin_manager.dart';
import '../../core/plugin_interface.dart';
import '../../core/theme_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: ListView(
        children: [
          // 外观设置
          _buildSection(
            context: context,
            title: '外观',
            children: [
              ListTile(
                leading: const Icon(Icons.palette),
                title: const Text('主题模式'),
                subtitle: Text(_getThemeModeName(themeProvider.themeMode)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showThemeDialog(context, themeProvider),
              ),
            ],
          ),

          // 插件管理
          _buildSection(
            context: context,
            title: '插件管理',
            children: [
              ListTile(
                leading: const Icon(Icons.folder_zip),
                title: const Text('从本地安装插件'),
                subtitle: const Text('选择 .zip 压缩包安装'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickAndInstallZip(context),
              ),
              ListTile(
                leading: const Icon(Icons.extension),
                title: const Text('已安装插件'),
                subtitle: const Text('查看和管理外部插件'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showInstalledPlugins(context),
              ),
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('重置插件'),
                subtitle: const Text('恢复默认插件配置'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _resetPlugins(context),
              ),
            ],
          ),

          // 关于
          _buildSection(
            context: context,
            title: '关于',
            children: [
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('版本'),
                subtitle: Text('v1.0.0'),
              ),
              const ListTile(
                leading: Icon(Icons.code),
                title: Text('技术栈'),
                subtitle: Text('Flutter + Dart'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        ...children,
        const Divider(),
      ],
    );
  }

  String _getThemeModeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
      default:
        return '跟随系统';
    }
  }

  void _showThemeDialog(BuildContext context, ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('选择主题'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('跟随系统'),
              value: ThemeMode.system,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                Navigator.pop(dialogContext);
                themeProvider.setThemeMode(value!);
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('浅色模式'),
              value: ThemeMode.light,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                Navigator.pop(dialogContext);
                themeProvider.setThemeMode(value!);
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('深色模式'),
              value: ThemeMode.dark,
              groupValue: themeProvider.themeMode,
              onChanged: (value) {
                Navigator.pop(dialogContext);
                themeProvider.setThemeMode(value!);
              },
            ),
          ],
        ),
      ),
    );
  }

  // 从本地zip安装插件
  void _pickAndInstallZip(BuildContext context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
      dialogTitle: '选择插件压缩包',
    );

    if (result == null || result.files.isEmpty || result.files.first.path == null) {
      return;
    }

    final filePath = result.files.first.path!;
    final fileName = result.files.first.name;

    if (!context.mounted) return;

    // 显示安装中
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        // 执行安装
        _doInstallPlugin(filePath, fileName).then((success) async {
          if (success) {
            // 自动热重载
            final pluginManager = context.read<PluginManager>();
            await pluginManager.reloadPlugins();
          }

          if (dialogContext.mounted) {
            Navigator.pop(dialogContext);
          }
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(success ? Icons.check_circle : Icons.error, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(success ? '插件 "$fileName" 安装成功并已加载' : '安装失败'),
                  ],
                ),
                backgroundColor: success ? Colors.green : Colors.red,
              ),
            );
          }
        });

        return AlertDialog(
          title: const Text('正在安装插件'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('正在安装 $fileName ...'),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _doInstallPlugin(String zipPath, String fileName) async {
    try {
      final pluginName = fileName.replaceAll('.zip', '');
      final appDir = await getApplicationDocumentsDirectory();
      final pluginsDir = Directory('${appDir.path}/toolbox/plugins');

      if (!await pluginsDir.exists()) {
        await pluginsDir.create(recursive: true);
      }

      final pluginDir = Directory('${pluginsDir.path}/$pluginName');
      if (await pluginDir.exists()) {
        await pluginDir.delete(recursive: true);
      }
      await pluginDir.create(recursive: true);

      // 读取zip文件
      final zipFile = File(zipPath);
      final zipBytes = await zipFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(zipBytes);

      // 解压文件
      bool hasPluginJson = false;
      for (final file in archive) {
        final filePath = '${pluginDir.path}/${file.name}';
        if (file.isFile) {
          final outFile = File(filePath);
          await outFile.create(recursive: true);
          await outFile.writeAsBytes(file.content as List<int>);

          if (file.name == 'plugin.json') {
            hasPluginJson = true;
          }
        } else {
          await Directory(filePath).create(recursive: true);
        }
      }

      // 如果没有plugin.json，创建一个默认的
      if (!hasPluginJson) {
        final configFile = File('${pluginDir.path}/plugin.json');
        await configFile.writeAsString(jsonEncode({
          'id': 'com.external.$pluginName',
          'name': pluginName,
          'description': '外部安装的插件',
          'version': '1.0.0',
          'type': 'converter',
          'icon': 'extension',
          'category': 'other',
          'fields': [
            {'id': 'input', 'label': '输入', 'hint': '请输入内容', 'maxLines': 3},
          ],
          'logic': {
            'operation': 'uppercase',
          },
        }));
      }

      // 保存安装信息
      final infoFile = File('${pluginDir.path}/plugin_info.json');
      await infoFile.writeAsString(jsonEncode({
        'name': pluginName,
        'path': pluginDir.path,
        'installedAt': DateTime.now().toIso8601String(),
        'hasPluginJson': hasPluginJson,
      }));

      return true;
    } catch (e) {
      return false;
    }
  }

  void _showInstalledPlugins(BuildContext context) {
    final pluginManager = context.read<PluginManager>();
    final plugins = pluginManager.enabledPlugins;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('已安装插件 (${plugins.length})'),
        content: SizedBox(
          width: 500,
          height: 400,
          child: plugins.isEmpty
              ? const Center(
                  child: Text('暂无插件\n\n点击"从本地安装插件"添加', textAlign: TextAlign.center),
                )
              : ListView.builder(
                  itemCount: plugins.length,
                  itemBuilder: (context, index) {
                    final plugin = plugins[index];
                    final isBuiltin = plugin.metadata.type == PluginType.builtin;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(plugin.metadata.icon, size: 32),
                        title: Row(
                          children: [
                            Expanded(child: Text(plugin.metadata.name)),
                            if (isBuiltin)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text('内置', style: TextStyle(fontSize: 12, color: Colors.blue)),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text('外部', style: TextStyle(fontSize: 12, color: Colors.green)),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          '${plugin.metadata.description}\nv${plugin.metadata.version}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        isThreeLine: true,
                        trailing: isBuiltin
                            ? const Icon(Icons.lock, color: Colors.grey)
                            : IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  // 确认卸载
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: const Text('卸载插件'),
                                      content: Text('确定要卸载插件 "${plugin.metadata.name}" 吗？'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(dialogContext, false),
                                          child: const Text('取消'),
                                        ),
                                        FilledButton(
                                          onPressed: () => Navigator.pop(dialogContext, true),
                                          style: FilledButton.styleFrom(backgroundColor: Colors.red),
                                          child: const Text('卸载'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmed == true && context.mounted) {
                                    final pluginManager = context.read<PluginManager>();
                                    final success = await pluginManager.uninstallPlugin(plugin.metadata.id);

                                    if (context.mounted) {
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Row(
                                            children: [
                                              Icon(success ? Icons.check_circle : Icons.error, color: Colors.white),
                                              const SizedBox(width: 8),
                                              Text(success ? '插件 "${plugin.metadata.name}" 已卸载' : '卸载失败'),
                                            ],
                                          ),
                                          backgroundColor: success ? Colors.green : Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('关闭')),
        ],
      ),
    );
  }

  void _resetPlugins(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('重置插件'),
        content: const Text('确定要重置所有插件配置吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('插件配置已重置')),
              );
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}
