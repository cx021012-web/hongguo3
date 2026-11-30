import 'package:flutter/material.dart';
import '../services/source_manager.dart';
import 'player_page.dart';

class DetailPage extends StatefulWidget {
  final Drama drama;
  final String sourceId;
  const DetailPage({super.key, required this.drama, required this.sourceId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  DramaDetail? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final source = SourceManager.getById(widget.sourceId);
    if (source == null) {
      setState(() => _loading = false);
      return;
    }
    final d = await source.getDetail(widget.drama.bookId);
    setState(() {
      _detail = d;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.drama.title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _detail == null
              ? const Center(child: Text('加载失败'))
              : Column(
                  children: [
                    if (widget.drama.cover.isNotEmpty)
                      Image.network(widget.drama.cover, height: 200, fit: BoxFit.cover),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(widget.drama.intro, maxLines: 4, overflow: TextOverflow.ellipsis),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _detail!.episodes.length,
                        itemBuilder: (ctx, i) {
                          final ep = _detail!.episodes[i];
                          return ListTile(
                            title: Text(ep.title),
                            trailing: const Icon(Icons.play_circle),
                            onTap: () {
                              Navigator.push(
                                ctx,
                                MaterialPageRoute(
                                  builder: (_) => PlayerPage(
                                    videoId: ep.videoId,
                                    title: '${widget.drama.title} - ${ep.title}',
                                    episodes: _detail!.episodes,
                                    currentIndex: i,
                                    sourceId: widget.sourceId,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}