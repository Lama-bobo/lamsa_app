part of 'live_translation_bloc.dart';

sealed class LiveTranslationEvent extends Equatable {
  const LiveTranslationEvent();

  @override
  List<Object?> get props => [];
}

final class LiveTranslationStarted extends LiveTranslationEvent {
  const LiveTranslationStarted();
}

/// إيقاف التتبع (مثلاً عند مغادرة الشاشة) لتحرير الكاميرا.
final class LiveTranslationStopped extends LiveTranslationEvent {
  const LiveTranslationStopped();
}

final class LiveTranslationFrameReceived extends LiveTranslationEvent {
  const LiveTranslationFrameReceived(this.frame);

  final TrackingFrame frame;

  @override
  List<Object?> get props => [frame];
}

final class LiveTranslationTextCleared extends LiveTranslationEvent {
  const LiveTranslationTextCleared();
}

final class LiveTranslationSpeakRequested extends LiveTranslationEvent {
  const LiveTranslationSpeakRequested();
}

final class LiveTranslationSpeakingChanged extends LiveTranslationEvent {
  const LiveTranslationSpeakingChanged({required this.isSpeaking});

  final bool isSpeaking;

  @override
  List<Object?> get props => [isSpeaking];
}

final class LiveTranslationSessionReset extends LiveTranslationEvent {
  const LiveTranslationSessionReset();
}