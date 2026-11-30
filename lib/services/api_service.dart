import 'package:dio/dio.dart';

class HongguoApi {
  static const String baseUrl = 'https://mov.cenguigui.cn/duanju/api.php';
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'User-Agent': 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)'},
  ));

  // 搜索漫剧 (tab_type=19 为漫剧)
  Future<List<Drama>> search(String keyword, {int page = 1}) async {
    try {
      final resp = await _dio.get(baseUrl, queryParameters: {
        'name': keyword,
        'page': page,
        'tab_type': 19, // 漫剧
        'showRawParams': false,
      });
      if (resp.data['code'] == 200) {
        final list = resp.data['data'] as List? ?? [];
        return list.map((e) => Drama.fromJson(e)).toList();
      }
    } catch (e) {
      print('Search error: $e');
    }
    return [];
  }

  // 获取详情与分集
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
      print('Detail error: $e');
    }
    return null;
  }

  // 获取播放地址，优先高清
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
        // 根据实际返回结构提取 url（可能是 video_url 或类似）
        return data['url'] ?? data['video_url'] ?? data['play_url'];
      }
    } catch (e) {
      print('PlayUrl error: $e');
    }
    return null;
  }
}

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
  // 更多字段...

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