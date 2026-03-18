import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inspiration.dart';
import '../providers/inspiration_provider.dart';
import 'detail_page.dart';
import 'input_page.dart';

/// 首页：灵感流列表
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

enum SortMode { timeDesc, timeAsc, typeAsc }

class _HomePageState extends State<HomePage> {
  int _categoryIndex = 0;
  String _query = '';
  SortMode _sortMode = SortMode.timeDesc;
  final _searchCtrl = TextEditingController();

  final _categories = ['全部', '文本', '音乐', '代码', '任务', '图片', '网页'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Inspiration> _applyFilter(List<Inspiration> source) {
    var list = _categoryIndex == 0
        ? List<Inspiration>.from(source)
        : source.where((i) => InspirationTypeMeta.of(i.type).label == _categories[_categoryIndex]).toList();

    if (_query.isNotEmpty) {
      list = list.where((i) => i.title.contains(_query) || i.content.contains(_query)).toList();
    }

    switch (_sortMode) {
      case SortMode.timeDesc:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortMode.timeAsc:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case SortMode.typeAsc:
        list.sort((a, b) => a.type.index.compareTo(b.type.index));
        break;
    }
    return list;
  }

  String get _sortLabel {
    switch (_sortMode) {
      case SortMode.timeDesc: return '最近更新';
      case SortMode.timeAsc: return '最早优先';
      case SortMode.typeAsc: return '按分类';
    }
  }

  void _showSortMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            _SortOption(label: '最近更新', icon: Icons.access_time,
                selected: _sortMode == SortMode.timeDesc,
                onTap: () { setState(() => _sortMode = SortMode.timeDesc); Navigator.pop(context); }),
            _SortOption(label: '最早优先', icon: Icons.history,
                selected: _sortMode == SortMode.timeAsc,
                onTap: () { setState(() => _sortMode = SortMode.timeAsc); Navigator.pop(context); }),
            _SortOption(label: '按分类', icon: Icons.category_outlined,
                selected: _sortMode == SortMode.typeAsc,
                onTap: () { setState(() => _sortMode = SortMode.typeAsc); Navigator.pop(context); }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InspirationProvider>();
    final items = _applyFilter(provider.items);

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0FDF4),
        elevation: 0,
        title: const Text('小田助理',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Color(0xFF64748B)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索栏
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) {
                setState(() => _query = v);
                context.read<InspirationProvider>().load(keyword: v.isEmpty ? null : v);
              },
              decoration: InputDecoration(
                hintText: '搜索灵感...',
                hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          // 分类筛选
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _categories.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => setState(() => _categoryIndex = i),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: _categoryIndex == i ? const Color(0xFF10B981) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _categories[i],
                    style: TextStyle(
                      fontSize: 13,
                      color: _categoryIndex == i ? Colors.white : const Color(0xFF64748B),
                      fontWeight: _categoryIndex == i ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // 排序行
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text('共 ${items.length} 条',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showSortMenu(context),
                  child: Row(
                    children: [
                      Text(_sortLabel,
                          style: const TextStyle(
                              fontSize: 13, color: Color(0xFF10B981), fontWeight: FontWeight.w500)),
                      const SizedBox(width: 2),
                      const Icon(Icons.unfold_more, size: 16, color: Color(0xFF10B981)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 列表
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
                : items.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: items.length,
                        itemBuilder: (_, i) => _InspirationCard(
                          item: items[i],
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => DetailPage(item: items[i])),
                            );
                            // 返回后刷新列表
                            if (context.mounted) {
                              context.read<InspirationProvider>().load();
                            }
                          },
                        ),
                      ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          child: SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const InputPage()),
                );
                if (context.mounted) {
                  context.read<InspirationProvider>().load();
                }
              },
              icon: const Icon(Icons.add, color: Colors.white, size: 22),
              label: const Text('记录灵感',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 4,
                shadowColor: const Color(0xFF10B981).withOpacity(0.4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _SortOption({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: selected ? const Color(0xFF10B981) : const Color(0xFF64748B)),
      title: Text(label,
          style: TextStyle(
              color: selected ? const Color(0xFF10B981) : const Color(0xFF1E293B),
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
      trailing: selected ? const Icon(Icons.check, color: Color(0xFF10B981)) : null,
      onTap: onTap,
    );
  }
}

class _InspirationCard extends StatelessWidget {
  final Inspiration item;
  final VoidCallback onTap;
  const _InspirationCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final type = InspirationTypeMeta.of(item.type);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: type.bgColor, borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(type.icon, size: 12, color: type.color),
                      const SizedBox(width: 4),
                      Text(type.label, style: TextStyle(fontSize: 11, color: type.color)),
                    ],
                  ),
                ),
                const Spacer(),
                if (item.sourceApp != null) ...[
                  const Icon(Icons.link, size: 12, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 2),
                  Text(item.sourceApp!, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                  const SizedBox(width: 8),
                ],
                Text(_fmt(item.createdAt),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              ],
            ),
            const SizedBox(height: 8),
            if (item.title.isNotEmpty)
              Text(item.title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
            if (item.title.isNotEmpty) const SizedBox(height: 4),
            Text(item.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.5)),
            if (item.scheduledAt != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.alarm, size: 13, color: Color(0xFF10B981)),
                  const SizedBox(width: 4),
                  Text('提醒：${_fmt(item.scheduledAt!)}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF10B981))),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime dt) =>
      '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lightbulb_outline, size: 64, color: Color(0xFFD1FAE5)),
          SizedBox(height: 16),
          Text('还没有灵感记录', style: TextStyle(fontSize: 16, color: Color(0xFF94A3B8))),
          SizedBox(height: 8),
          Text('点击下方按钮，开始记录你的第一个灵感',
              style: TextStyle(fontSize: 13, color: Color(0xFFCBD5E1))),
        ],
      ),
    );
  }
}
