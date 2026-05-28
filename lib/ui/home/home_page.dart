import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/plugin_manager.dart';
import '../../core/plugin_interface.dart';
import '../plugin_detail/plugin_detail_page.dart';
import '../settings/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _searchQuery = '';
  PluginCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final pluginManager = context.watch<PluginManager>();
    final plugins = _searchQuery.isNotEmpty
        ? pluginManager.searchPlugins(_searchQuery)
        : _selectedCategory != null
            ? pluginManager.getPluginsByCategory(_selectedCategory!)
            : pluginManager.enabledPlugins;

    return Scaffold(
      appBar: AppBar(
        title: const Text('工具箱'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索栏
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBar(
              hintText: '搜索工具...',
              leading: const Icon(Icons.search),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          // 分类筛选
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildCategoryChip(null, '全部'),
                _buildCategoryChip(PluginCategory.developer, '开发工具'),
                _buildCategoryChip(PluginCategory.text, '文本处理'),
                _buildCategoryChip(PluginCategory.data, '数据工具'),
                _buildCategoryChip(PluginCategory.image, '图片工具'),
                _buildCategoryChip(PluginCategory.system, '系统工具'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 工具列表
          Expanded(
            child: plugins.isEmpty
                ? const Center(child: Text('没有找到工具'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _getCrossAxisCount(context),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.2,
                    ),
                    itemCount: plugins.length,
                    itemBuilder: (context, index) {
                      return _buildPluginCard(context, plugins[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 5;
    if (width > 900) return 4;
    if (width > 600) return 3;
    return 2;
  }

  Widget _buildCategoryChip(PluginCategory? category, String label) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = selected ? category : null;
          });
        },
      ),
    );
  }

  Widget _buildPluginCard(BuildContext context, ToolPlugin plugin) {
    final meta = plugin.metadata;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PluginDetailPage(plugin: plugin),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                meta.icon,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                meta.name,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                meta.description,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
