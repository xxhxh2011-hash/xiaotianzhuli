import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inspiration.dart';
import '../providers/inspiration_provider.dart';
import '../services/classify_service.dart';
import '../services/voice_service.dart';

/// 录入页：文字/语音输入 + AI分类 + 类型选择 + 定时提醒 + 保存
class InputPage extends StatefulWidget {
  /// 编辑模式时传入已有灵感
  final Inspiration? editItem;
  const InputPage({super.key, this.editItem});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  InspirationTypeEnum _selectedType = InspirationTypeEnum.text;
  bool _isVoice = false;
  bool _isRecording = false;
  bool _isTranscribing = false;
  DateTime? _scheduledAt;
  InspirationTypeEnum? _aiSuggested;

  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _classify = ClassifyService();
  final _voice = VoiceService();

  bool get _isEdit => widget.editItem != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final item = widget.editItem!;
      _titleCtrl.text = item.title;
      _contentCtrl.text = item.content;
      _selectedType = item.type;
      _scheduledAt = item.scheduledAt;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _voice.cancel();
    super.dispose();
  }

  void _onContentChanged(String text) {
    final suggested = _classify.suggest(text);
    setState(() => _aiSuggested = suggested);
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      // 停止录音，开始转写
      await _voice.stopAndTranscribe().then((text) {
        if (!mounted) return;
        setState(() => _isTranscribing = false);
        if (text == null || text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('转写失败，请检查网络或重试')),
          );
          return;
        }
        setState(() {
          _contentCtrl.text = text;
          if (_titleCtrl.text.isEmpty) {
            _titleCtrl.text = text.length > 12 ? '${text.substring(0, 12)}...' : text;
          }
        });
        _onContentChanged(text);
      });
      setState(() {
        _isRecording = false;
        _isTranscribing = true;
      });
    } else {
      final ok = await _voice.startRecording();
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('麦克风权限未授权，请在系统设置中开启'),
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }
      setState(() => _isRecording = true);
    }
  }

  Future<void> _submit() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('内容不能为空')),
      );
      return;
    }

    final provider = context.read<InspirationProvider>();
    final now = DateTime.now();

    if (_isEdit) {
      final updated = Inspiration(
        id: widget.editItem!.id,
        title: _titleCtrl.text.trim(),
        content: content,
        type: _selectedType,
        createdAt: widget.editItem!.createdAt,
        scheduledAt: _scheduledAt,
        sourceApp: widget.editItem!.sourceApp,
        sourceUrl: widget.editItem!.sourceUrl,
      );
      await provider.update(updated);
    } else {
      final newItem = Inspiration(
        id: '${now.millisecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        content: content,
        type: _selectedType,
        createdAt: now,
        scheduledAt: _scheduledAt,
      );
      await provider.add(newItem);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;
    setState(() {
      _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0FDF4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF1E293B)),
          onPressed: () {
            if (_contentCtrl.text.isNotEmpty) {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('放弃编辑？'),
                  content: const Text('内容尚未保存，确认离开？'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('继续编辑')),
                    TextButton(
                      onPressed: () { Navigator.pop(context); Navigator.pop(context); },
                      child: const Text('放弃', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(_isEdit ? '编辑灵感' : '记录灵感',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 输入区
            _isVoice
                ? _VoiceInput(
                    isRecording: _isRecording,
                    isTranscribing: _isTranscribing,
                    onToggle: _toggleRecording,
                    transcribed: _contentCtrl.text)
                : _TextInput(titleCtrl: _titleCtrl, contentCtrl: _contentCtrl,
                    onContentChanged: _onContentChanged),
            const SizedBox(height: 16),
            // AI 分类提示
            if (_aiSuggested != null) ...[
              _AiClassifyHint(
                suggested: InspirationTypeMeta.of(_aiSuggested!).label,
                onAccept: () => setState(() {
                  _selectedType = _aiSuggested!;
                  _aiSuggested = null;
                }),
              ),
              const SizedBox(height: 16),
            ],
            // 类型选择
            const Text('内容类型',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
            const SizedBox(height: 10),
            _TypeSelector(selected: _selectedType, onSelect: (t) => setState(() => _selectedType = t)),
            const SizedBox(height: 16),
            // 定时提醒（任务类型时展开）
            if (_selectedType == InspirationTypeEnum.task)
              _SchedulePicker(scheduledAt: _scheduledAt, onPick: _pickDateTime),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, -2))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 文字/语音切换
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    _ToggleTab(label: '文字输入', icon: Icons.keyboard,
                        selected: !_isVoice, onTap: () => setState(() => _isVoice = false)),
                    _ToggleTab(label: '语音输入', icon: Icons.mic,
                        selected: _isVoice, onTap: () => setState(() => _isVoice = true)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 2,
                  ),
                  child: Text(_isEdit ? '保存修改' : '保存灵感',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 子组件 ──────────────────────────────────────────

class _ToggleTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ToggleTab({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF10B981) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? Colors.white : const Color(0xFF64748B)),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontSize: 14,
                      color: selected ? Colors.white : const Color(0xFF64748B),
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextInput extends StatelessWidget {
  final TextEditingController titleCtrl;
  final TextEditingController contentCtrl;
  final ValueChanged<String> onContentChanged;
  const _TextInput({required this.titleCtrl, required this.contentCtrl, required this.onContentChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: titleCtrl,
          decoration: InputDecoration(
            hintText: '标题（可选）',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: contentCtrl,
          onChanged: onContentChanged,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: '说说你的灵感...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}

class _VoiceInput extends StatelessWidget {
  final bool isRecording;
  final bool isTranscribing;
  final VoidCallback onToggle;
  final String transcribed;
  const _VoiceInput({
    required this.isRecording,
    required this.isTranscribing,
    required this.onToggle,
    required this.transcribed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          GestureDetector(
            onTap: isTranscribing ? null : onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isRecording ? 88 : 72,
              height: isRecording ? 88 : 72,
              decoration: BoxDecoration(
                color: isTranscribing
                    ? const Color(0xFFF59E0B)
                    : isRecording
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF0FDF4),
                shape: BoxShape.circle,
                boxShadow: isRecording
                    ? [BoxShadow(color: const Color(0xFF10B981).withOpacity(0.4), blurRadius: 24, spreadRadius: 4)]
                    : [],
              ),
              child: isTranscribing
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                    )
                  : Icon(
                      isRecording ? Icons.stop : Icons.mic,
                      color: isRecording ? Colors.white : const Color(0xFF10B981),
                      size: 36,
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isTranscribing
                ? 'AI 转写中...'
                : isRecording
                    ? '正在录音，点击停止...'
                    : '点击开始语音录入',
            style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          if (transcribed.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(transcribed,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B), height: 1.5)),
            ),
          ],
        ],
      ),
    );
  }
}

class _AiClassifyHint extends StatelessWidget {
  final String suggested;
  final VoidCallback onAccept;
  const _AiClassifyHint({required this.suggested, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF6EE7B7)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF10B981)),
          const SizedBox(width: 8),
          Text('AI 建议分类为「$suggested」',
              style: const TextStyle(fontSize: 13, color: Color(0xFF10B981))),
          const Spacer(),
          GestureDetector(
            onTap: onAccept,
            child: const Text('采用',
                style: TextStyle(fontSize: 13, color: Color(0xFF10B981), fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _TypeSelector extends StatelessWidget {
  final InspirationTypeEnum selected;
  final ValueChanged<InspirationTypeEnum> onSelect;
  const _TypeSelector({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: InspirationTypeEnum.values.map((t) {
        final meta = InspirationTypeMeta.of(t);
        final isSelected = selected == t;
        return GestureDetector(
          onTap: () => onSelect(t),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? meta.bgColor : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isSelected ? meta.color : const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(meta.icon, size: 14, color: meta.color),
                const SizedBox(width: 6),
                Text(meta.label, style: TextStyle(fontSize: 13, color: meta.color)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SchedulePicker extends StatelessWidget {
  final DateTime? scheduledAt;
  final VoidCallback onPick;
  const _SchedulePicker({required this.scheduledAt, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Icon(Icons.alarm, color: Color(0xFF10B981)),
          const SizedBox(width: 10),
          Text(
            scheduledAt != null
                ? '${scheduledAt!.month}/${scheduledAt!.day} ${scheduledAt!.hour.toString().padLeft(2, '0')}:${scheduledAt!.minute.toString().padLeft(2, '0')}'
                : '设置提醒时间',
            style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
          ),
          const Spacer(),
          TextButton(
            onPressed: onPick,
            child: Text(scheduledAt != null ? '修改' : '选择时间',
                style: const TextStyle(color: Color(0xFF10B981))),
          ),
        ],
      ),
    );
  }
}
