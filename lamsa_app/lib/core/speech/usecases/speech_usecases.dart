import 'package:lamsa_app/core/speech/domain/services/stt_service.dart';
import 'package:lamsa_app/core/speech/domain/services/tts_service.dart';
import 'package:lamsa_app/features/settings/domain/repositories/settings_repository.dart';


/// ينطق النص بالسرعة المحفوظة في الإعدادات
class SpeakText {
  final TtsService tts;
  final SettingsRepository settings;
  const SpeakText({required this.tts, required this.settings});

  Future<void> call(
    String text, {
    void Function(bool isSpeaking)? onSpeaking,
  }) async {
    final s = await settings.getSettings();
    await tts.speak(text, rate: s.speechRate, onSpeaking: onSpeaking);
  }

  Future<void> stop() => tts.stop();
}

class StartListening {
  final SttService stt;
  const StartListening(this.stt);

  Future<SttAvailability> call({
    required void Function(String text, bool isFinal) onResult,
    void Function(bool isListening)? onListeningChanged,
    void Function(String message)? onError,
  }) async {
    final availability = await stt.initialize();
    if (availability != SttAvailability.ready) return availability;
    await stt.startListening(
      onResult: onResult,
      onListeningChanged: onListeningChanged,
      onError: onError,
    );
    return availability;
  }
}

class StopListening {
  final SttService stt;
  const StopListening(this.stt);
  Future<void> call() => stt.stopListening();
}