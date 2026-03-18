import 'package:flutter/material.dart';

enum InspirationTypeEnum { text, music, code, task, image, file, webpage }

class InspirationTypeMeta {
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const InspirationTypeMeta({
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  static InspirationTypeMeta of(InspirationTypeEnum type) {
    switch (type) {
      case InspirationTypeEnum.text:
        return const InspirationTypeMeta(
            label: '文本', icon: Icons.notes,
            color: Color(0xFF64748B), bgColor: Color(0xFFF1F5F9));
      case InspirationTypeEnum.music:
        return const InspirationTypeMeta(
            label: '音乐', icon: Icons.music_note,
            color: Color(0xFF7C3AED), bgColor: Color(0xFFF5F3FF));
      case InspirationTypeEnum.code:
        return const InspirationTypeMeta(
            label: '代码', icon: Icons.code,
            color: Color(0xFF0EA5E9), bgColor: Color(0xFFF0F9FF));
      case InspirationTypeEnum.task:
        return const InspirationTypeMeta(
            label: '任务', icon: Icons.alarm,
            color: Color(0xFFF97316), bgColor: Color(0xFFFFF7ED));
      case InspirationTypeEnum.image:
        return const InspirationTypeMeta(
            label: '图片', icon: Icons.image_outlined,
            color: Color(0xFF10B981), bgColor: Color(0xFFF0FDF4));
      case InspirationTypeEnum.file:
        return const InspirationTypeMeta(
            label: '文件', icon: Icons.attach_file,
            color: Color(0xFF64748B), bgColor: Color(0xFFF8FAFC));
      case InspirationTypeEnum.webpage:
        return const InspirationTypeMeta(
            label: '网页', icon: Icons.language,
            color: Color(0xFFE11D48), bgColor: Color(0xFFFFF1F2));
    }
  }
}

class Inspiration {
  final String id;
  final String title;
  final String content;
  final InspirationTypeEnum type;
  final DateTime createdAt;
  final DateTime? scheduledAt;
  final String? sourceApp;
  final String? sourceUrl;

  const Inspiration({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.createdAt,
    this.scheduledAt,
    this.sourceApp,
    this.sourceUrl,
  });
}

