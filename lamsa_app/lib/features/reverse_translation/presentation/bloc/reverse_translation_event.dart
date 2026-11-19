part of 'reverse_translation_bloc.dart';

sealed class ReverseTranslationEvent extends Equatable {
  const ReverseTranslationEvent();

  @override
  List<Object?> get props => [];
}

final class ReverseTranslationMicToggled extends ReverseTranslationEvent {
  const ReverseTranslationMicToggled();
}

final class ReverseTranslationSpeechResultReceived
    extends ReverseTranslationEvent {
  const ReverseTranslationSpeechResultReceived(this.result);

  final SpeechRecognitionResult result;

  @override
  List<Object?> get props => [result];
}

final class ReverseTranslationSpeedChanged extends ReverseTranslationEvent {
  const ReverseTranslationSpeedChanged(this.speed);

  final PlaybackSpeed speed;

  @override
  List<Object?> get props => [speed];
}

final class ReverseTranslationReplayRequested extends ReverseTranslationEvent {
  const ReverseTranslationReplayRequested();
}

final class ReverseTranslationSpeakRequested extends ReverseTranslationEvent {
  const ReverseTranslationSpeakRequested();
}

final class ReverseTranslationSpeakingChanged extends ReverseTranslationEvent {
  const ReverseTranslationSpeakingChanged({required this.isSpeaking});

  final bool isSpeaking;

  @override
  List<Object?> get props => [isSpeaking];
}
final class ReverseTranslationListeningEnded extends ReverseTranslationEvent {
  const ReverseTranslationListeningEnded();
}