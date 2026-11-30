import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PromptsPage extends StatelessWidget {
  const PromptsPage({super.key});

  static const List<Map<String, String>> workBuddyPrompts = [
    {
      'title': '漫剧超分增强提示词（WorkBuddy风格）',
      'content': '''你是专业漫剧画面增强专家。请针对以下红果漫剧画面进行超分辨率优化：
- 重点强化出场人物线条与表情细节
- 提升背景清晰度与纹理
- 去除模糊与压缩伪影
- 保持动漫/漫剧风格，避免真人化
- 输出高质量描述或参数建议

输入画面描述：[粘贴截图描述或当前画面]
要求：自然、锐利、适合移动端播放。'''
    },
    {
      'title': 'AI漫剧分镜脚本（WorkBuddy版）',
      'content': '''角色：专业漫剧编剧。
主题：[你的主题]
要求：
1. 竖屏 9:16，适合短剧
2. 分镜清晰，每镜标注画面、动作、运镜
3. 人物表情生动，背景细节丰富
4. 输出表格格式
5. 适合后续超分处理的高清风格描述'''
    },
    {
      'title': '去模糊与画质提升通用提示',
      'content': '''对漫剧视频帧进行去模糊化处理：
- 人物面部与服装细节优先
- 背景建筑/场景纹理增强
- 抗锯齿平滑边缘
- 保持原有色彩与风格
- 避免过度锐化产生光晕'''
    },
    {
      'title': '播放卡顿排查提示',
      'content': '''分析短剧播放卡顿与自动跳转下一集加载慢的问题：
可能原因：缓冲不足、网络、解码、预加载缺失。
建议：增大缓冲、预取下一集地址、硬件解码、降低超分档位。'''
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('提示词模板 (WorkBuddy版)')),
      body: ListView.builder(
        itemCount: workBuddyPrompts.length,
        itemBuilder: (ctx, i) {
          final p = workBuddyPrompts[i];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ExpansionTile(
              title: Text(p['title']!),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(p['content']!),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('复制提示词'),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: p['content']!));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已复制')));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}