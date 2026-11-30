import 'package:flutter/material.dart';
import '../services/source_manager.dart';

class SourcePage extends StatelessWidget {
  const SourcePage({super.key});

  @override
  Widget build(BuildContext context) {
    final sources = SourceManager.sources;
    return Scaffold(
      appBar: AppBar(title: const Text('站源管理')),
      body: ListView.builder(
        itemCount: sources.length,
        itemBuilder: (ctx, i) {
          final s = sources[i];
          return ListTile(
            title: Text(s.name),
            subtitle: Text(s.description),
            trailing: const Icon(Icons.check_circle, color: Colors.green),
            onTap: () {
              // 可扩展为切换当前源
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已选择：${s.name}')));
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('添加站源'),
              content: const Text('模块化架构已就绪。\n后续可支持从 JSON / 远程规则导入新站源（类似小果影视模块）。'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('知道了')),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}