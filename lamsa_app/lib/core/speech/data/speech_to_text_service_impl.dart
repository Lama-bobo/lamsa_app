import 'package:speech_to_text/speech_to_text.dart';
import '../domain/services/stt_service.dart';

class SpeechToTextServiceImpl implements SttService {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;
  String _localeId = 'ar_SA';

  void Function(bool)? _onListening;
  void Function(String)? _onError;

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<SttAvailability> initialize() async {
    if (_initialized) return SttAvailability.ready;

    // initialize() بيطلب إذن الميكروفون (وإذن التعرّف على الكلام بـ iOS)
    final ok = await _speech.initialize(
      onStatus: (s) => _onListening?.call(s == 'listening'),
      onError: (e) => _onError?.call(e.errorMsg),
    );

    if (!ok) {
      final granted = await _speech.hasPermission;
      return granted ? SttAvailability.unavailable : SttAvailability.permissionDenied;
    }

    // نختار أول لغة عربية متوفرة على الجهاز
    final locales = await _speech.locales();
    for (final l in locales) {
      if (l.localeId.toLowerCase().startsWith('ar')) {
        _localeId = l.localeId;
        break;
      }
    }
    _initialized = true;
    return SttAvailability.ready;
  }

  @override
  Future<void> startListening({
    required void Function(String text, bool isFinal) onResult,
    void Function(bool isListening)? onListeningChanged,
    void Function(String message)? onError,
  }) async {
    _onListening = onListeningChanged;
    _onError = onError;
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: _localeId,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 4),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
      onResult: (r) => onResult(r.recognizedWords, r.finalResult),
    );
  }

  @override
  Future<void> stopListening() => _speech.stop();
}