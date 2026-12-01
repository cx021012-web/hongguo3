import 'package:dio/dio.dart';

/// 站源抽象基类，支持模块化添加
abstract class VideoSource {
  String get id;
  String get name;
  String get description;

  Future<List<Drama>> search(String keyword, {int page = 1});
  Future<DramaDetail?> getDetail(String bookId);
  Future<String?> getPlayUrl(String videoId, {String level = '1080p'});
}

/// 内置红果漫剧站源
class HongguoManjuSource implements VideoSource {
  @override
  String get id => 'hongguo_manju';
  @override
  String get name => '红果漫剧';
  @override
  String get description => '红果平台漫剧/动画短剧（tab_type=19）';

  static const String baseUrl = 'https://api-v2.cenguigui.cn/api/duanju/api.php';
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'User-Agent': 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)'},
  ));

  @override
  Future<List<Drama>> search(String keyword, {int page = 1}) async {
    try {
      final resp = await _dio.get(baseUrl, queryParameters: {
        'name': keyword,
        'page': page,
        'tab_type': 19,
        'showRawParams': false,
      });
      if (resp.data['code'] == 200) {
        final list = resp.data['data'] as List? ?? [];
        return list.map((e) => Drama.fromJson(e)).toList();
      }
    } catch (e) {
      print('Hongguo search error: $e');
    }
    return [];
  }

  @override
  Future<DramaDetail?> getDetail(String bookId) async {
    try {
      final resp = await _dio.get(baseUrl, queryParameters: {
        'book_id': bookId,
        'showRawParams': false,
      });
      if (resp.data['code'] == 200) {
        return DramaDetail.fromJson(resp.data['data']);
      }
    } catch (e) {
      print('Hongguo detail error: $e');
    }
    return null;
  }

  @override
  Future<String?> getPlayUrl(String videoId, {String level = '1080p'}) async {
    try {
      final resp = await _dio.get(baseUrl, queryParameters: {
        'video_id': videoId,
        'type': 'json',
        'level': level,
        'showRawParams': false,
      });
      if (resp.data['code'] == 200) {
        final data = resp.data['data'];
        return data['url'] ?? data['video_url'] ?? data['play_url'];
      }
    } catch (e) {
      print('Hongguo playUrl error: $e');
    }
    return null;
  }
}

/// 站源管理器（可扩展添加更多源）
class SourceManager {
  static final List<VideoSource> _sources = [
    HongguoManjuSource(),
    // 以后可在这里添加更多源，或从本地 JSON / 远程加载
  ];

  static List<VideoSource> get sources => List.unmodifiable(_sources);

  static VideoSource? getById(String id) {
    try {
      return _sources.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  static void addSource(VideoSource source) {
    if (!_sources.any((s) => s.id == source.id)) {
      _sources.add(source);
    }
  }
}

// 数据模型（复用）
class Drama {
  final String bookId;
  final String title;
  final String cover;
  final String intro;
  final String author;
  final int episodeCount;

  Drama({required this.bookId, required this.title, required this.cover, required this.intro, required this.author, required this.episodeCount});

  factory Drama.fromJson(Map<String, dynamic> json) => Drama(
    bookId: json['book_id']?.toString() ?? '',
    title: json['title'] ?? '',
    cover: json['cover'] ?? '',
    intro: json['intro'] ?? '',
    author: json['author'] ?? '',
    episodeCount: int.tryParse(json['episode_cnt']?.toString() ?? '0') ?? 0,
  );
}

class DramaDetail {
  final String title;
  final List<Episode> episodes;

  DramaDetail({required this.title, required this.episodes});

  factory DramaDetail.fromJson(Map<String, dynamic> json) {
    final eps = (json['episodes'] ?? json['list'] ?? []) as List;
    return DramaDetail(
      title: json['title'] ?? '',
      episodes: eps.map((e) => Episode.fromJson(e)).toList(),
    );
  }
}

class Episode {
  final String videoId;
  final String title;
  final int index;

  Episode({required this.videoId, required this.title, required this.index});

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    videoId: json['video_id']?.toString() ?? json['id']?.toString() ?? '',
    title: json['title'] ?? '第${json['index'] ?? ''}集',
    index: int.tryParse(json['index']?.toString() ?? '0') ?? 0,
  );
}
