import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// 语音录入服务：用 record 包录音 + 硅基流动 SenseVoice ASR 转写
class VoiceService {
  static final VoiceService _instance = VoiceService._();
  VoiceService._();
  factory VoiceService() => _instance;

  static const _apiKey = 'sk-txkdjafpjuktiymbeflalduumdwlcagrwarawwnkekblyfea';
  static const _apiUrl = 'https://api.siliconflow.cn/v1/audio/transcriptions';
  static const _model = 'FunAudioLLM/SenseVoiceSmall';

  final _recorder = AudioRecorder();
  String? _recordPath;
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  /// 检查麦克风权限
  Future<bool> hasPermission() async {
    return await _recorder.hasPermission();
  }

  /// 开始录音，返回是否成功
  Future<bool> startRecording() async {
    try {
      final hasPerms = await _recorder.hasPermission();
      if (!hasPerms) return false;

      final dir = await getTemporaryDirectory();
      _recordPath = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 16000),
        path: _recordPath!,
      );
      _isRecording = true;
      return true;
    } catch (e) {
      print('录音启动失败: $e');
      _isRecording = false;
      return false;
    }
  }

  /// 停止录音并调用 ASR 转写，返回识别文字（失败返回 null）
  Future<String?> stopAndTranscribe() async {
    try {
      await _recorder.stop();
      _isRecording = false;

      if (_recordPath == null) return null;
      final file = File(_recordPath!);
      if (!await file.exists()) return null;

      final text = await _transcribe(file);
      // 清理临时文件
      await file.delete().catchError((_) => file);
      _recordPath = null;
      return text;
    } catch (e) {
      print('停止录音失败: $e');
      _isRecording = false;
      return null;
    }
  }

  /// 取消录音
  Future<void> cancel() async {
    try {
      await _recorder.stop();
    } catch (_) {}
    _isRecording = false;
    if (_recordPath != null) {
      final file = File(_recordPath!);
      await file.delete().catchError((_) => file);
      _recordPath = null;
    }
  }

  /// 调用硅基流动 ASR API
  Future<String?> _transcribe(File audioFile) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_apiUrl))
        ..headers['Authorization'] = 'Bearer $_apiKey'
        ..fields['model'] = _model
        ..files.add(await http.MultipartFile.fromPath('file', audioFile.path));

      final response = await request.send().timeout(const Duration(seconds: 30));
      final body = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final json = jsonDecode(body);
        return (json['text'] as String?)?.trim();
      } else {
        print('ASR 请求失败 ${response.statusCode}: $body');
        return null;
      }
    } catch (e) {
      print('ASR 转写异常: $e');
      return null;
    }
  }
}
