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

/// 内置红果漫剧站源（当前为测试数据）
class HongguoManjuSource implements VideoSource {
  @override
  String get id => 'hongguo_manju';
  @override
  String get name => '红果漫剧';
  @override
  String get description => '红果平台漫剧/动画短剧（测试模式）';

  static const String baseUrl = 'https://api-v2.cenguigui.cn/api/duanju/api.php';
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'User-Agent': 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)'},
  ));

  @override
  Future<List<Drama>> search(String keyword, {int page = 1}) async {
    // 临时假数据，方便测试播放和超分
    await Future.delayed(const Duration(milliseconds: 400));
    return [
      Drama(
        bookId: 'test001',
        title: '吃神者（测试）',
        cover: 'https://picsum.photos/200/300',
        intro: '这是一部测试用的漫剧，用来验证播放和超分功能。',
        author: '测试作者',
        episodeCount: 3,
      ),
      Drama(
        bookId: 'test002',
        title: '重生之我是超分大师',
        cover: 'https://picsum.photos/201/301',
        intro: '测试剧 2，可正常进入详情和播放页。',
        author: '测试作者',
        episodeCount: 5,
      ),
      Drama(
        bookId: 'test003',
        title: '万界漫剧超分测试',
        cover: 'https://picsum.photos/202/302',
        intro: '测试剧 3',
        author: '测试作者',
        episodeCount: 2,
      ),
    ];
  }

  @override
  Future<DramaDetail?> getDetail(String bookId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return DramaDetail(
      title: '测试剧集',
      episodes: [
        Episode(videoId: 'ep1', title: '第1集', index: 1),
        Episode(videoId: 'ep2', title: '第2集', index: 2),
        Episode(videoId: 'ep3', title: '第3集', index: 3),
      ],
    );
  }

  @override
  Future<String?> getPlayUrl(String videoId, {String level = '1080p'}) async {
    // 返回一个公开的测试视频地址（可正常播放）
    return 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
  }
}

/// 站源管理器（可扩展添加更多源）
class SourceManager {
  static final List<VideoSource> _sources = [
    HongguoManjuSource(),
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

// 数据模型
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
