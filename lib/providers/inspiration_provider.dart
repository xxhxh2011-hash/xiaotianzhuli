import 'package:flutter/material.dart';
import '../models/inspiration.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';

/// 灵感状态管理（Provider）
/// 所有页面通过 context.watch / context.read 访问
class InspirationProvider extends ChangeNotifier {
  final _db = DbService();
  final _notif = NotificationService();

  List<Inspiration> _items = [];
  bool _loading = false;

  List<Inspiration> get items => _items;
  bool get loading => _loading;

  /// 加载所有灵感（支持关键词搜索）
  Future<void> load({String? keyword}) async {
    _loading = true;
    // 用 microtask 避免在 build 期间触发 notifyListeners
    Future.microtask(notifyListeners);
    _items = await _db.queryAll(keyword: keyword);
    _loading = false;
    notifyListeners();
  }

  /// 新增灵感
  Future<void> add(Inspiration item) async {
    await _db.insert(item);
    // 如果有定时提醒，调度通知
    if (item.scheduledAt != null) {
      await _notif.schedule(
        id: item.id.hashCode,
        title: item.title.isNotEmpty ? item.title : '小田助理提醒',
        scheduledAt: item.scheduledAt!,
      );
    }
    await load();
  }

  /// 更新灵感
  Future<void> update(Inspiration item) async {
    await _db.update(item);
    // 重新调度提醒
    await _notif.cancel(item.id.hashCode);
    if (item.scheduledAt != null) {
      await _notif.schedule(
        id: item.id.hashCode,
        title: item.title.isNotEmpty ? item.title : '小田助理提醒',
        scheduledAt: item.scheduledAt!,
      );
    }
    await load();
  }

  /// 删除灵感
  Future<void> delete(String id) async {
    await _notif.cancel(id.hashCode);
    await _db.delete(id);
    await load();
  }
}
