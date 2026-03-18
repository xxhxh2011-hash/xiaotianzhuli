import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/inspiration.dart';

/// 本地数据库服务（sqflite）
/// 负责灵感数据的增删改查
class DbService {
  static final DbService _instance = DbService._();
  static Database? _db;

  DbService._();
  factory DbService() => _instance;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'xiaotian.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE inspirations (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            type TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            scheduled_at INTEGER,
            source_app TEXT,
            source_url TEXT
          )
        ''');
      },
    );
  }

  /// 插入一条灵感
  Future<void> insert(Inspiration item) async {
    final database = await db;
    await database.insert(
      'inspirations',
      _toMap(item),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 查询所有灵感（支持关键词搜索）
  Future<List<Inspiration>> queryAll({String? keyword}) async {
    final database = await db;
    List<Map<String, dynamic>> rows;
    if (keyword != null && keyword.isNotEmpty) {
      rows = await database.query(
        'inspirations',
        where: 'title LIKE ? OR content LIKE ?',
        whereArgs: ['%$keyword%', '%$keyword%'],
        orderBy: 'created_at DESC',
      );
    } else {
      rows = await database.query(
        'inspirations',
        orderBy: 'created_at DESC',
      );
    }
    return rows.map(_fromMap).toList();
  }

  /// 更新一条灵感
  Future<void> update(Inspiration item) async {
    final database = await db;
    await database.update(
      'inspirations',
      _toMap(item),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// 删除一条灵感
  Future<void> delete(String id) async {
    final database = await db;
    await database.delete(
      'inspirations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Map<String, dynamic> _toMap(Inspiration item) => {
        'id': item.id,
        'title': item.title,
        'content': item.content,
        'type': item.type.name,
        'created_at': item.createdAt.millisecondsSinceEpoch,
        'scheduled_at': item.scheduledAt?.millisecondsSinceEpoch,
        'source_app': item.sourceApp,
        'source_url': item.sourceUrl,
      };

  Inspiration _fromMap(Map<String, dynamic> map) => Inspiration(
        id: map['id'] as String,
        title: map['title'] as String,
        content: map['content'] as String,
        type: InspirationTypeEnum.values.firstWhere(
          (e) => e.name == map['type'],
          orElse: () => InspirationTypeEnum.text,
        ),
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        scheduledAt: map['scheduled_at'] != null
            ? DateTime.fromMillisecondsSinceEpoch(map['scheduled_at'] as int)
            : null,
        sourceApp: map['source_app'] as String?,
        sourceUrl: map['source_url'] as String?,
      );
}
