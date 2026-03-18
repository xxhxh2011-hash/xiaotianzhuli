import '../models/inspiration.dart';

/// AI 自动分类服务（本地关键词规则）
/// MVP 阶段用关键词匹配，后续可替换为 API 调用
class ClassifyService {
  static final ClassifyService _instance = ClassifyService._();
  ClassifyService._();
  factory ClassifyService() => _instance;

  /// 根据内容推断类型，返回 null 表示无建议
  InspirationTypeEnum? suggest(String content) {
    if (content.isEmpty) return null;

    final text = content.toLowerCase();

    // 音乐：歌词、旋律、副歌、节拍、和弦
    if (_contains(text, ['歌词', '旋律', '副歌', '节拍', '和弦', '编曲', '作词'])) {
      return InspirationTypeEnum.music;
    }

    // 代码：编程关键词
    if (_contains(text, ['def ', 'function', 'class ', 'import ', 'const ', 'var ', '// ', '/* ', 'return ', 'async '])) {
      return InspirationTypeEnum.code;
    }

    // 任务：时间/提醒相关
    if (_contains(text, ['提醒', '明天', '后天', '点钟', '截止', '记得', '别忘', '待办', 'todo'])) {
      return InspirationTypeEnum.task;
    }

    // 网页：URL
    if (text.contains('http://') || text.contains('https://') || text.contains('www.')) {
      return InspirationTypeEnum.webpage;
    }

    return null;
  }

  bool _contains(String text, List<String> keywords) =>
      keywords.any((k) => text.contains(k));
}
