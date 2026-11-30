import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:media_kit/media_kit.dart';
import 'pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized(); // 初始化更流畅的播放内核
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const MyApp(),
    ),
  );
}

class AppState extends ChangeNotifier {
  // 超分模式: 0关闭, 1效率(Anime4K Fast), 2质量(Anime4K HQ)
  int superResMode = 1;
  bool preloadNext = true;
  double bufferSize = 20.0; // 更大缓冲减少卡顿
  String currentSourceId = 'hongguo_manju';

  void updateSuperRes(int mode) {
    superResMode = mode;
    notifyListeners();
  }

  void togglePreload(bool v) {
    preloadNext = v;
    notifyListeners();
  }

  void setSource(String id) {
    currentSourceId = id;
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '红果漫剧超分',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent, brightness: Brightness.dark),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}