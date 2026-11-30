import 'package:flutter_tts/flutter_tts.dart';
import '../domain/services/tts_service.dart';

/// المكان الوحيد الذي يُنشئ FlutterTts: كل نسخة جديدة منه تستولي على قناة
/// الأحداث المشتركة، فتتوقف أحداث البدء/الانتهاء عند النسخ الأقدم.
class FlutterTtsService implements TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  void Function(bool)? _onSpeaking;

  Future<void> _init() async {
    if (_ready) return;
    _tts.setStartHandler(() => _onSpeaking?.call(true));
    _tts.setCompletionHandler(() => _onSpeaking?.call(false));
    _tts.setCancelHandler(() => _onSpeaking?.call(false));
    _tts.setErrorHandler((_) => _onSpeaking?.call(false));
    await _tts.setLanguage('ar-SA');
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _ready = true;
  }

  @override
  Future<void> speak(
    String text, {
    required double rate,
    void Function(bool isSpeaking)? onSpeaking,
  }) async {
    if (text.trim().isEmpty) return;
    await _init();
    await _tts.stop(); // لا نطق متداخل عند الضغط المتكرر
    _onSpeaking?.call(false); // المتحدث السابق انتهى دوره
    _onSpeaking = onSpeaking;
    // 1.0 (عادي) -> 0.5 في flutter_tts
    await _tts.setSpeechRate((0.5 * rate).clamp(0.1, 1.0));
    await _tts.speak(text);
  }

  @override
  Future<void> stop() => _tts.stop();
}
