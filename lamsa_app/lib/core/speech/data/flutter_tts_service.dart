import 'package:flutter_tts/flutter_tts.dart';
import '../domain/services/tts_service.dart';

class FlutterTtsService implements TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.setLanguage('ar'); // العربية
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _ready = true;
  }

  @override
  Future<void> speak(String text, {required double rate}) async {
    if (text.trim().isEmpty) return;
    await _init();
    await _tts.stop(); // لا نطق متداخل عند الضغط المتكرر
    // 1.0 (عادي) -> 0.5 في flutter_tts
    await _tts.setSpeechRate((0.5 * rate).clamp(0.1, 1.0));
    await _tts.speak(text);
  }

  @override
  Future<void> stop() => _tts.stop();
}