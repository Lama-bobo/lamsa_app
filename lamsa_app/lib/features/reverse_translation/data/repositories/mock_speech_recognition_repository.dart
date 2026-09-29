import 'dart:async';

import 'package:lamsa_app/features/reverse_translation/domain/entities/speech_recognition_result.dart';
import 'package:lamsa_app/features/reverse_translation/domain/repositories/speech_recognition_repository.dart';

/// محاكاة STT: تبني الجملة كلمة كلمة كأنها نتائج جزئية حقيقية، ثم ترسل النتيجة النهائية.
class MockSpeechRecognitionRepository implements SpeechRecognitionRepository {
  MockSpeechRecognitionRepository({
    this.wordInterval = const Duration(milliseconds: 380),
  });

  final Duration wordInterval;

  static const List<String> _phrases = [
    'أهلاً وسهلاً بك',
    'كيف يمكنني مساعدتك اليوم',
    'تشرفت بمعرفتك',
    'هل أنت بخير الآن',
    'أراك لاحقاً إن شاء الله',
  ];

  StreamController<SpeechRecognitionResult>? _controller;
  Timer? _timer;
  int _phraseIndex = 0;

  @override
  Stream<SpeechRecognitionResult> startListening() {
    _timer?.cancel();
    unawaited(_controller?.close());

    final controller = StreamController<SpeechRecognitionResult>();
    _controller = controller;

    final phrase = _phrases[_phraseIndex % _phrases.length];
    _phraseIndex++;
    final words = phrase.split(' ');

    var emitted = '';
    var wordIndex = 0;

    _timer = Timer.periodic(wordInterval, (timer) {
      if (wordIndex >= words.length) {
        controller.add(SpeechRecognitionResult(text: phrase, isFinal: true));
        timer.cancel();
        return;
      }
      emitted = emitted.isEmpty ? words[wordIndex] : '$emitted ${words[wordIndex]}';
      controller.add(SpeechRecognitionResult(text: emitted, isFinal: false));
      wordIndex++;
    });

    return controller.stream;
  }

  @override
  Future<void> stopListening() async {
    _timer?.cancel();
    await _controller?.close();
    _controller = null;
  }
}