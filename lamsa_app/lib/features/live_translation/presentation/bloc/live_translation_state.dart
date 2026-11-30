part of 'live_translation_bloc.dart';

enum LiveTranslationStatus { initial, running }

final class LiveTranslationState extends Equatable {
  const LiveTranslationState({
    this.status = LiveTranslationStatus.initial,
    this.landmarks = const <HandLandmark>[],
    this.handDetected = false,
    this.translatedText = '',
    this.confidence = 0,
    this.isSpeaking = false,
    this.sourceAspectRatio,
  });

  final LiveTranslationStatus status;
  final List<HandLandmark> landmarks;
  final bool handDetected;
  final String translatedText;
  final double confidence;
  final bool isSpeaking;
  final double? sourceAspectRatio;

  LiveTranslationState copyWith({
    LiveTranslationStatus? status,
    List<HandLandmark>? landmarks,
    bool? handDetected,
    String? translatedText,
    double? confidence,
    bool? isSpeaking,
    double? sourceAspectRatio,
  }) {
    return LiveTranslationState(
      status: status ?? this.status,
      landmarks: landmarks ?? this.landmarks,
      handDetected: handDetected ?? this.handDetected,
      translatedText: translatedText ?? this.translatedText,
      confidence: confidence ?? this.confidence,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      sourceAspectRatio: sourceAspectRatio ?? this.sourceAspectRatio,
    );
  }

  @override
  List<Object?> get props => [
        status,
        landmarks,
        handDetected,
        translatedText,
        confidence,
        isSpeaking,
        sourceAspectRatio,
      ];
}