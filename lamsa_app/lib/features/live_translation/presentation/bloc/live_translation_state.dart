part of 'live_translation_bloc.dart';

enum LiveTranslationStatus { initial, running }

final class LiveTranslationState extends Equatable {
  const LiveTranslationState({
    this.status = LiveTranslationStatus.initial,
    this.landmarks = const <HandLandmark>[],
    this.handDetected = false,
    this.translatedText = '',
    this.lastPhrase = '',
    this.confidence = 0,
    this.isSpeaking = false,
    this.phraseCount = 0,
    this.sourceAspectRatio,
  });

  final LiveTranslationStatus status;
  final List<HandLandmark> landmarks;
  final bool handDetected;
  /// الجملة المتراكمة من كل الكلمات.
  final String translatedText;

  /// آخر كلمة تم التعرف عليها.
  final String lastPhrase;
  final double confidence;
  final bool isSpeaking;

  /// يزيد مع كل نتيجة جديدة، ليُسجَّل تكرار نفس النص أيضاً.
  final int phraseCount;
  final double? sourceAspectRatio;

  LiveTranslationState copyWith({
    LiveTranslationStatus? status,
    List<HandLandmark>? landmarks,
    bool? handDetected,
    String? translatedText,
    String? lastPhrase,
    double? confidence,
    bool? isSpeaking,
    int? phraseCount,
    double? sourceAspectRatio,
  }) {
    return LiveTranslationState(
      status: status ?? this.status,
      landmarks: landmarks ?? this.landmarks,
      handDetected: handDetected ?? this.handDetected,
      translatedText: translatedText ?? this.translatedText,
      lastPhrase: lastPhrase ?? this.lastPhrase,
      confidence: confidence ?? this.confidence,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      phraseCount: phraseCount ?? this.phraseCount,
      sourceAspectRatio: sourceAspectRatio ?? this.sourceAspectRatio,
    );
  }

  @override
  List<Object?> get props => [
        status,
        landmarks,
        handDetected,
        lastPhrase,
        translatedText,
        confidence,
        phraseCount,
        isSpeaking,
        sourceAspectRatio,
      ];
}