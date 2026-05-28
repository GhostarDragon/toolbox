import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/plugin_manager.dart';
import 'core/theme_provider.dart';
import 'ui/home/home_page.dart';
import 'plugins/builtin/json_formatter_plugin.dart';
import 'plugins/builtin/base64_codec_plugin.dart';
import 'plugins/builtin/timestamp_converter_plugin.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final pluginManager = PluginManager();
  final themeProvider = ThemeProvider();

  // 注册内置插件
  await pluginManager.register(JsonFormatterPlugin());
  await pluginManager.register(Base64CodecPlugin());
  await pluginManager.register(TimestampConverterPlugin());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: pluginManager),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const ToolboxApp(),
    ),
  );
}

class ToolboxApp extends StatelessWidget {
  const ToolboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: '工具箱',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      themeMode: themeProvider.themeMode,
      home: const HomePage(),
    );
  }
}
