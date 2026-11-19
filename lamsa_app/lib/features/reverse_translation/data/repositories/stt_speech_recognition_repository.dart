import 'dart:async';

import 'package:lamsa_app/core/speech/domain/services/stt_service.dart';
import 'package:lamsa_app/features/reverse_translation/domain/entities/speech_recognition_result.dart';
import 'package:lamsa_app/features/reverse_translation/domain/repositories/speech_recognition_repository.dart';

/// تنفيذ حقيقي: بيسمع الميكروفون عبر SttService وبيحوّل النتائج لـ Stream
/// بنفس شكل الـ Mock (نتائج جزئية ثم نتيجة نهائية).
class SttSpeechRecognitionRepository implements SpeechRecognitionRepository {
  SttSpeechRecognitionRepository(this._stt);

  final SttService _stt;

  StreamController<SpeechRecognitionResult>? _controller;
  String _lastText = '';
  bool _finalSent = false;

  @override
  Stream<SpeechRecognitionResult> startListening() {
    unawaited(_closeCurrent());

    final controller = StreamController<SpeechRecognitionResult>();
    _controller = controller;
    _lastText = '';
    _finalSent = false;

    unawaited(_begin(controller));
    return controller.stream;
  }

  Future<void> _begin(StreamController<SpeechRecognitionResult> controller) async {
    // بيطلب إذن الميكروفون أول مرة
    final availability = await _stt.initialize();
    if (availability != SttAvailability.ready) {
      await _finish(controller); // لا إذن أو غير متوفر: نسكّر بهدوء
      return;
    }

    await _stt.startListening(
      onResult: (text, isFinal) {
        if (controller.isClosed) return;
        if (text.trim().isEmpty && !isFinal) return;

        _lastText = text;
        if (isFinal) _finalSent = true;
        controller.add(SpeechRecognitionResult(text: text, isFinal: isFinal));

        if (isFinal) unawaited(_finish(controller));
      },
      onListeningChanged: (listening) {
        // نمهل شوي عشان النتيجة النهائية تلحق توصل قبل ما نسكّر
        if (!listening) {
          Future.delayed(
            const Duration(milliseconds: 600),
            () => _finish(controller),
          );
        }
      },
      onError: (_) => unawaited(_finish(controller)),
    );
  }

  /// بيسكّر الـ Stream. وإذا ما وصلت نتيجة نهائية بس في نص جزئي، بيرسله كنهائي.
  Future<void> _finish(StreamController<SpeechRecognitionResult> controller) async {
    if (controller.isClosed) return;
    if (!_finalSent && _lastText.trim().isNotEmpty) {
      _finalSent = true;
      controller.add(SpeechRecognitionResult(text: _lastText, isFinal: true));
    }
    await controller.close();
    if (identical(_controller, controller)) _controller = null;
  }

  Future<void> _closeCurrent() async {
    final c = _controller;
    _controller = null;
    if (c != null && !c.isClosed) await c.close();
  }

  @override
  Future<void> stopListening() async {
    await _stt.stopListening();
    final c = _controller;
    if (c != null) {
      // مهلة قصيرة لوصول آخر نتيجة
      await Future.delayed(const Duration(milliseconds: 300));
      await _finish(c);
    }
  }
}