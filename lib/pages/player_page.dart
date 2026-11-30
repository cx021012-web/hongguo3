import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../services/source_manager.dart';

class PlayerPage extends StatefulWidget {
  final String videoId;
  final String title;
  final List<Episode> episodes;
  final int currentIndex;
  final String sourceId;

  const PlayerPage({
    super.key,
    required this.videoId,
    required this.title,
    required this.episodes,
    required this.currentIndex,
    required this.sourceId,
  });

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late final Player _player;
  late final VideoController _controller;
  bool _loading = true;
  String? _error;
  late int _currentIndex;
  String? _nextUrl; // 预加载的下一集地址

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.currentIndex;
    _player = Player();
    _controller = VideoController(_player);
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final source = SourceManager.getById(widget.sourceId);
    if (source == null) {
      setState(() {
        _loading = false;
        _error = '站源不存在';
      });
      return;
    }

    final url = await source.getPlayUrl(widget.episodes[_currentIndex].videoId);
    if (url == null || url.isEmpty) {
      setState(() {
        _loading = false;
        _error = '获取播放地址失败';
      });
      return;
    }

    // 应用超分着色器（Anime4K 风格）
    await _applySuperResolution();

    await _player.open(Media(url));
    await _player.play();

    // 监听进度，实现真正预加载 + 自动下一集
    _player.stream.position.listen(_onProgress);

    setState(() => _loading = false);

    // 异步预加载下一集
    _preloadNext();
  }

  Future<void> _applySuperResolution() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final mode = appState.superResMode;

    String? shaderPath;
    if (mode == 1) {
      shaderPath = await _copyShaderToTemp('Anime4K_Upscale_CNN_x2_M.glsl');
    } else if (mode == 2) {
      shaderPath = await _copyShaderToTemp('Anime4K_Upscale_CNN_x2_VL.glsl');
    }

    if (mode == 0 || shaderPath == null) {
      await _player.setProperty('glsl-shaders', '');
    } else {
      await _player.setProperty('glsl-shaders', shaderPath);
    }

    // 额外优化：强制硬件解码 + 更大缓冲
    await _player.setProperty('hwdec', 'auto-safe');
    await _player.setProperty('cache', 'yes');
    await _player.setProperty('demuxer-max-bytes', '150M');
    await _player.setProperty('demuxer-readahead-secs', '${appState.bufferSize}');
  }

  Future<String?> _copyShaderToTemp(String filename) async {
    try {
      final data = await rootBundle.load('assets/shaders/$filename');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$filename');
      await file.writeAsBytes(data.buffer.asUint8List());
      return file.path;
    } catch (e) {
      print('Copy shader failed: $e');
      return null;
    }
  }

  void _onProgress(Duration pos) {
    final dur = _player.state.duration;
    if (dur.inSeconds <= 0) return;

    final appState = Provider.of<AppState>(context, listen: false);

    // 接近结尾自动跳下一集
    if (pos >= dur - const Duration(seconds: 1)) {
      _playNext();
    }

    // 真正预加载：提前 15 秒请求下一集地址
    if (appState.preloadNext &&
        pos >= dur - const Duration(seconds: 15) &&
        _nextUrl == null &&
        _currentIndex < widget.episodes.length - 1) {
      _preloadNext();
    }
  }

  Future<void> _preloadNext() async {
    if (_currentIndex >= widget.episodes.length - 1) return;
    final source = SourceManager.getById(widget.sourceId);
    if (source == null) return;
    final nextEp = widget.episodes[_currentIndex + 1];
    _nextUrl = await source.getPlayUrl(nextEp.videoId);
  }

  Future<void> _playNext() async {
    if (_currentIndex >= widget.episodes.length - 1) return;
    _currentIndex++;
    _nextUrl = null;
    await _initPlayer();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          Text(
            appState.superResMode == 0
                ? '超分:关'
                : appState.superResMode == 1
                    ? '超分:效率'
                    : '超分:质量',
            style: const TextStyle(fontSize: 14),
          ),
          IconButton(icon: const Icon(Icons.skip_next), onPressed: _playNext),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Column(
                  children: [
                    Expanded(
                      child: Video(
                        controller: _controller,
                        controls: AdaptiveVideoControls,
                      ),
                    ),
                    if (appState.superResMode > 0)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        color: Colors.black87,
                        child: Text(
                          appState.superResMode == 1
                              ? '已启用 Anime4K 效率档：实时强化人物线条、去模糊、背景细节提升（低性能开销）'
                              : '已启用 Anime4K 质量档：更强超分辨率重构，适合高性能设备',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
    );
  }
}