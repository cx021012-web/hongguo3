import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('播放与画质设置')),
      body: ListView(
        children: [
          const ListTile(
            title: Text('画质增强（Anime4K 实时超分）'),
            subtitle: Text('真实生效：强化人物线条、背景细节、去模糊。仅针对漫剧风格。'),
          ),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('关闭')),
              ButtonSegment(value: 1, label: Text('效率档')),
              ButtonSegment(value: 2, label: Text('质量档')),
            ],
            selected: {appState.superResMode},
            onSelectionChanged: (s) => appState.updateSuperRes(s.first),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('预加载下一集'),
            subtitle: const Text('提前拉取地址，跳集几乎无等待'),
            value: appState.preloadNext,
            onChanged: appState.togglePreload,
          ),
          ListTile(
            title: const Text('缓冲大小'),
            subtitle: Text('${appState.bufferSize.toInt()} 秒（已增大以减少卡顿）'),
          ),
          const Divider(),
          const ListTile(
            title: Text('播放内核'),
            subtitle: Text('已切换到 media_kit (libmpv)，支持硬件解码、着色器超分、更稳定缓冲。'),
          ),
          const ListTile(
            title: Text('超分说明'),
            subtitle: Text('效率档 = Anime4K Fast（推荐日常）\n质量档 = Anime4K HQ（高性能设备）\n着色器文件需放在 assets/shaders/ 目录。'),
          ),
        ],
      ),
    );
  }
}