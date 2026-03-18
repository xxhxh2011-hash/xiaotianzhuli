import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/inspiration.dart';
import '../providers/inspiration_provider.dart';
import 'input_page.dart';

/// 详情页：展示完整灵感 + 编辑/删除
class DetailPage extends StatelessWidget {
  final Inspiration item;
  const DetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final type = InspirationTypeMeta.of(item.type);
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0FDF4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // 编辑
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF10B981)),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => InputPage(editItem: item)),
              );
              if (context.mounted) Navigator.pop(context);
            },
          ),
          // 删除
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFF94A3B8)),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 类型标签
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: type.bgColor, borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(type.icon, size: 14, color: type.color),
                  const SizedBox(width: 6),
                  Text(type.label,
                      style: TextStyle(fontSize: 13, color: type.color, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // 标题
            if (item.title.isNotEmpty) ...[
              Text(item.title,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), height: 1.4)),
              const SizedBox(height: 10),
            ],
            // 创建时间
            Row(
              children: [
                const Icon(Icons.access_time, size: 13, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(_fmt(item.createdAt),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              ],
            ),
            // 定时提醒
            if (item.scheduledAt != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(Icons.alarm, size: 14, color: Color(0xFFF97316)),
                    const SizedBox(width: 6),
                    Text('提醒时间：${_fmt(item.scheduledAt!)}',
                        style: const TextStyle(fontSize: 13, color: Color(0xFFF97316))),
                  ],
                ),
              ),
            ],
            // 来源
            if (item.sourceApp != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(Icons.link, size: 14, color: Color(0xFFE11D48)),
                    const SizedBox(width: 6),
                    Text('来源：${item.sourceApp}',
                        style: const TextStyle(fontSize: 13, color: Color(0xFFE11D48))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            const Divider(color: Color(0xFFE2E8F0)),
            const SizedBox(height: 16),
            // 正文
            Text(item.content,
                style: const TextStyle(fontSize: 16, color: Color(0xFF334155), height: 1.8)),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: Row(
          children: [
            _BottomAction(
              icon: Icons.copy,
              label: '复制',
              onTap: () {
                Clipboard.setData(ClipboardData(text: '${item.title}\n${item.content}'));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已复制到剪贴板')),
                );
              },
            ),
            _BottomAction(
              icon: Icons.share_outlined,
              label: '分享',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('删除后不可恢复，确认删除这条灵感？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // 关闭 dialog
              await context.read<InspirationProvider>().delete(item.id);
              if (context.mounted) Navigator.pop(context); // 返回首页
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

class _BottomAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _BottomAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: const Color(0xFF64748B)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
          ],
        ),
      ),
    );
  }
}
