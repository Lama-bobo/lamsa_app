import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamsa_app/core/speech/usecases/speech_usecases.dart';
import 'package:lamsa_app/features/reverse_translation/domain/entities/speech_recognition_result.dart';
import 'package:lamsa_app/features/reverse_translation/domain/repositories/speech_recognition_repository.dart';
part 'reverse_translation_event.dart';
part 'reverse_translation_state.dart';

class ReverseTranslationBloc
    extends Bloc<ReverseTranslationEvent, ReverseTranslationState> {
   ReverseTranslationBloc({
    required SpeechRecognitionRepository repository,
    required SpeakText speakText,
  })  : _repository = repository,
        _speakText = speakText,
        super(const ReverseTranslationState()) {
    on<ReverseTranslationMicToggled>(_onMicToggled);
    on<ReverseTranslationSpeechResultReceived>(_onSpeechResultReceived);
    on<ReverseTranslationSpeedChanged>(_onSpeedChanged);
        on<ReverseTranslationListeningEnded>((event, emit) {
      if (state.isListening) {
        emit(state.copyWith(listeningStatus: ReverseListeningStatus.idle));
      }
    });
    on<ReverseTranslationReplayRequested>(_onReplayRequested);
    on<ReverseTranslationSpeakRequested>(_onSpeakRequested);
    on<ReverseTranslationSpeakingChanged>(_onSpeakingChanged);
  }

  final SpeechRecognitionRepository _repository;
  final SpeakText _speakText;
  StreamSubscription<SpeechRecognitionResult>? _subscription;

  Future<void> _onMicToggled(
    ReverseTranslationMicToggled event,
    Emitter<ReverseTranslationState> emit,
  ) async {
    if (state.isListening) {
      await _subscription?.cancel();
      await _repository.stopListening();
      emit(state.copyWith(listeningStatus: ReverseListeningStatus.idle));
      return;
    }

    await _subscription?.cancel();
    emit(
      state.copyWith(
        listeningStatus: ReverseListeningStatus.listening,
        liveText: '',
      ),
    );
        _subscription = _repository.startListening().listen(
      (result) => add(ReverseTranslationSpeechResultReceived(result)),
      onDone: () {
        if (!isClosed) add(const ReverseTranslationListeningEnded());
      },
    );}

  void _onSpeechResultReceived(
    ReverseTranslationSpeechResultReceived event,
    Emitter<ReverseTranslationState> emit,
  ) {
    final result = event.result;

    if (result.isFinal) {
      emit(
        state.copyWith(
          listeningStatus: ReverseListeningStatus.idle,
          liveText: '',
          recognizedText: result.text,
          resultCount: state.resultCount + 1,
          replayTick: state.replayTick + 1,
        ),
      );
    } else {
      emit(state.copyWith(liveText: result.text));
    }
  }

  void _onSpeedChanged(
    ReverseTranslationSpeedChanged event,
    Emitter<ReverseTranslationState> emit,
  ) {
    emit(state.copyWith(speed: event.speed));
  }

  void _onReplayRequested(
    ReverseTranslationReplayRequested event,
    Emitter<ReverseTranslationState> emit,
  ) {
    if (state.recognizedText.isEmpty) return;
    emit(state.copyWith(replayTick: state.replayTick + 1));
  }

  Future<void> _onSpeakRequested(
    ReverseTranslationSpeakRequested event,
    Emitter<ReverseTranslationState> emit,
  ) async {
    final text = state.recognizedText.trim();
    if (text.isEmpty) return;

    try {
      await _speakText(text, onSpeaking: (speaking) {
        if (!isClosed) {
          add(ReverseTranslationSpeakingChanged(isSpeaking: speaking));
        }
      });
    } catch (_) {
      emit(state.copyWith(isSpeaking: false));
    }
  }

  void _onSpeakingChanged(
    ReverseTranslationSpeakingChanged event,
    Emitter<ReverseTranslationState> emit,
  ) {
    emit(state.copyWith(isSpeaking: event.isSpeaking));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await _repository.stopListening();
    try {
      await _speakText.stop();
    } catch (_) {
      // تجاهل أخطاء الإيقاف عند الإغلاق.
    }
    return super.close();
  }
}