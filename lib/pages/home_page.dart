import 'package:flutter/material.dart';
import '../services/source_manager.dart';
import 'detail_page.dart';
import 'prompts_page.dart';
import 'settings_page.dart';
import 'source_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Drama> _results = [];
  bool _loading = false;
  VideoSource? _currentSource;

  @override
  void initState() {
    super.initState();
    _currentSource = SourceManager.sources.first;
  }

  Future<void> _search() async {
    if (_searchCtrl.text.isEmpty || _currentSource == null) return;
    setState(() => _loading = true);
    final res = await _currentSource!.search(_searchCtrl.text);
    setState(() {
      _results = res;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('红果漫剧超分'),
        actions: [
          IconButton(
            icon: const Icon(Icons.source),
            tooltip: '站源管理',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SourcePage())),
          ),
          IconButton(
            icon: const Icon(Icons.description),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PromptsPage())),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_currentSource != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text('当前站源：${_currentSource!.name}', style: const TextStyle(color: Colors.grey)),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: '搜索漫剧名称...',
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (_) => _search(),
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          Expanded(
            child: _results.isEmpty
                ? const Center(child: Text('搜索红果漫剧\n已启用真实 Anime4K 超分 + 流畅播放内核'))
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (ctx, i) {
                      final d = _results[i];
                      return ListTile(
                        leading: d.cover.isNotEmpty
                            ? Image.network(d.cover, width: 60, height: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image))
                            : const Icon(Icons.movie),
                        title: Text(d.title),
                        subtitle: Text('${d.author} · ${d.episodeCount}集'),
                        onTap: () => Navigator.push(
                          ctx,
                          MaterialPageRoute(
                            builder: (_) => DetailPage(drama: d, sourceId: _currentSource!.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}