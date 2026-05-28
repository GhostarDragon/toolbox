import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'plugin_interface.dart';
import 'config_plugin.dart';

/// 插件管理器 - 负责插件的注册、加载、卸载和生命周期管理
class PluginManager extends ChangeNotifier {
  final Map<String, ToolPlugin> _plugins = {};
  final Map<String, bool> _enabledState = {};
  final Map<String, PluginContext> _contexts = {};

  /// 获取所有已注册的插件
  List<ToolPlugin> get allPlugins => _plugins.values.toList();

  /// 获取所有已启用的插件
  List<ToolPlugin> get enabledPlugins {
    return _plugins.entries
        .where((entry) => _enabledState[entry.key] ?? true)
        .map((entry) => entry.value)
        .toList();
  }

  /// 注册插件
  Future<void> register(ToolPlugin plugin) async {
    final id = plugin.metadata.id;
    if (_plugins.containsKey(id)) {
      throw Exception('Plugin $id already registered');
    }

    _plugins[id] = plugin;
    _enabledState[id] = true;

    final context = PluginContext(
      showMessage: (message) {
        // 消息回调，可由UI层实现
      },
      refreshUI: () => notifyListeners(),
    );
    _contexts[id] = context;

    await plugin.initialize(context);
    notifyListeners();
  }

  /// 注销插件
  Future<void> unregister(String pluginId) async {
    final plugin = _plugins[pluginId];
    if (plugin == null) return;

    await plugin.dispose();
    _plugins.remove(pluginId);
    _enabledState.remove(pluginId);
    _contexts.remove(pluginId);
    notifyListeners();
  }

  /// 获取插件
  ToolPlugin? getPlugin(String pluginId) {
    return _plugins[pluginId];
  }

  /// 按分类获取插件
  List<ToolPlugin> getPluginsByCategory(PluginCategory category) {
    return enabledPlugins
        .where((p) => p.metadata.category == category)
        .toList();
  }

  /// 搜索插件
  List<ToolPlugin> searchPlugins(String query) {
    if (query.isEmpty) return enabledPlugins;

    final lowerQuery = query.toLowerCase();
    return enabledPlugins.where((plugin) {
      final meta = plugin.metadata;
      return meta.name.toLowerCase().contains(lowerQuery) ||
          meta.description.toLowerCase().contains(lowerQuery) ||
          meta.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  /// 启用/禁用插件
  void togglePlugin(String pluginId, bool enabled) {
    if (_plugins.containsKey(pluginId)) {
      _enabledState[pluginId] = enabled;
      notifyListeners();
    }
  }

  /// 检查插件是否启用
  bool isPluginEnabled(String pluginId) {
    return _enabledState[pluginId] ?? false;
  }

  /// 热重载插件列表
  Future<void> reloadPlugins() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final pluginsDir = Directory('${appDir.path}/toolbox/plugins');

      if (!await pluginsDir.exists()) {
        notifyListeners();
        return;
      }

      // 获取已扫描的插件ID列表
      final existingIds = Set<String>.from(_plugins.keys);

      // 扫描已安装的插件
      final pluginDirs = pluginsDir.listSync().whereType<Directory>();

      for (final pluginDir in pluginDirs) {
        final configFile = File('${pluginDir.path}/plugin.json');

        // 尝试加载配置驱动插件
        if (await configFile.exists()) {
          try {
            final content = await configFile.readAsString();
            final config = jsonDecode(content) as Map<String, dynamic>;
            final pluginId = config['id'] ?? '';

            // 只加载新插件，跳过已存在的
            if (pluginId.isNotEmpty && !existingIds.contains(pluginId)) {
              final plugin = ConfigPlugin(config, pluginDir.path);
              await register(plugin);
              existingIds.add(pluginId);
            }
          } catch (e) {
            debugPrint('Failed to load plugin from ${configFile.path}: $e');
          }
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Failed to reload plugins: $e');
      notifyListeners();
    }
  }

  /// 卸载外部插件
  Future<bool> uninstallPlugin(String pluginId) async {
    try {
      // 从内存中移除
      if (_plugins.containsKey(pluginId)) {
        await _plugins[pluginId]!.dispose();
        _plugins.remove(pluginId);
        _enabledState.remove(pluginId);
        _contexts.remove(pluginId);
      }

      // 从磁盘删除
      final appDir = await getApplicationDocumentsDirectory();
      final pluginsDir = Directory('${appDir.path}/toolbox/plugins');

      if (await pluginsDir.exists()) {
        // 查找并删除插件目录
        final pluginDirs = pluginsDir.listSync().whereType<Directory>();
        for (final dir in pluginDirs) {
          final configFile = File('${dir.path}/plugin.json');
          if (await configFile.exists()) {
            final content = await configFile.readAsString();
            final config = jsonDecode(content) as Map<String, dynamic>;
            if (config['id'] == pluginId) {
              await dir.delete(recursive: true);
              break;
            }
          }
        }
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Failed to uninstall plugin: $e');
      return false;
    }
  }

  /// 获取插件数量
  int get pluginCount => _plugins.length;

  @override
  void dispose() {
    for (final plugin in _plugins.values) {
      plugin.dispose();
    }
    _plugins.clear();
    _enabledState.clear();
    _contexts.clear();
    super.dispose();
  }
}
