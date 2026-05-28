import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'plugin_interface.dart';

/// 外部插件配置
class ExternalPluginConfig {
  final String id;
  final String name;
  final String description;
  final String version;
  final String author;
  final List<String> tags;
  final String category;
  final String filePath;

  const ExternalPluginConfig({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    this.author = 'Unknown',
    this.tags = const [],
    this.category = 'other',
    required this.filePath,
  });

  factory ExternalPluginConfig.fromJson(Map<String, dynamic> json, String filePath) {
    return ExternalPluginConfig(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown',
      description: json['description'] ?? '',
      version: json['version'] ?? '1.0.0',
      author: json['author'] ?? 'Unknown',
      tags: List<String>.from(json['tags'] ?? []),
      category: json['category'] ?? 'other',
      filePath: filePath,
    );
  }
}

/// 插件加载器 - 负责加载和管理外部插件
class PluginLoader {
  final List<ExternalPluginConfig> _installedPlugins = [];

  List<ExternalPluginConfig> get installedPlugins => List.unmodifiable(_installedPlugins);

  /// 获取插件目录
  Future<Directory> getPluginDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final pluginDir = Directory('${appDir.path}/toolbox/plugins');
    if (!await pluginDir.exists()) {
      await pluginDir.create(recursive: true);
    }
    return pluginDir;
  }

  /// 加载已安装的外部插件配置
  Future<void> loadInstalledPlugins() async {
    _installedPlugins.clear();
    final pluginDir = await getPluginDirectory();
    final configFiles = pluginDir.listSync().whereType<File>().where(
          (f) => f.path.endsWith('.json'),
        );

    for (final file in configFiles) {
      try {
        final content = await file.readAsString();
        final json = jsonDecode(content) as Map<String, dynamic>;
        final config = ExternalPluginConfig.fromJson(json, file.path);
        if (config.id.isNotEmpty) {
          _installedPlugins.add(config);
        }
      } catch (e) {
        debugPrint('Failed to load plugin config: ${file.path}, error: $e');
      }
    }
  }

  /// 安装外部插件（从JSON配置文件）
  Future<ExternalPluginConfig?> installPlugin(String configJson) async {
    try {
      final json = jsonDecode(configJson) as Map<String, dynamic>;
      final id = json['id'] as String?;
      if (id == null || id.isEmpty) {
        throw Exception('插件ID不能为空');
      }

      final pluginDir = await getPluginDirectory();
      final configFile = File('${pluginDir.path}/$id.json');

      // 保存配置文件
      await configFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(json),
      );

      final config = ExternalPluginConfig.fromJson(json, configFile.path);
      _installedPlugins.add(config);
      return config;
    } catch (e) {
      debugPrint('Failed to install plugin: $e');
      return null;
    }
  }

  /// 卸载外部插件
  Future<bool> uninstallPlugin(String pluginId) async {
    try {
      final pluginDir = await getPluginDirectory();
      final configFile = File('${pluginDir.path}/$pluginId.json');
      if (await configFile.exists()) {
        await configFile.delete();
      }
      _installedPlugins.removeWhere((p) => p.id == pluginId);
      return true;
    } catch (e) {
      debugPrint('Failed to uninstall plugin: $e');
      return false;
    }
  }

  /// 导出插件配置
  String exportPluginConfig(ExternalPluginConfig config) {
    return const JsonEncoder.withIndent('  ').convert({
      'id': config.id,
      'name': config.name,
      'description': config.description,
      'version': config.version,
      'author': config.author,
      'tags': config.tags,
      'category': config.category,
    });
  }
}
