import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamsa_app/core/speech/usecases/speech_usecases.dart';
import '../domain/services/stt_service.dart';

enum VoiceStatus { idle, listening, permissionDenied, unavailable, error }

class VoiceInputState extends Equatable {
  final VoiceStatus status;
  final String text;
  final bool isFinal;
  final String? error;

  const VoiceInputState({
    this.status = VoiceStatus.idle,
    this.text = '',
    this.isFinal = false,
    this.error,
  });

  bool get isListening => status == VoiceStatus.listening;

  VoiceInputState copyWith({VoiceStatus? status, String? text, bool? isFinal, String? error}) =>
      VoiceInputState(
        status: status ?? this.status,
        text: text ?? this.text,
        isFinal: isFinal ?? this.isFinal,
        error: error,
      );

  @override
  List<Object?> get props => [status, text, isFinal, error];
}

class VoiceInputCubit extends Cubit<VoiceInputState> {
  final StartListening _start;
  final StopListening _stop;

  VoiceInputCubit({required StartListening startListening, required StopListening stopListening})
      : _start = startListening,
        _stop = stopListening,
        super(const VoiceInputState());

  /// زر الميكروفون: يبدأ أو يوقف
  Future<void> toggle() => state.isListening ? stop() : start();

  Future<void> start() async {
    emit(const VoiceInputState(status: VoiceStatus.listening));

    final availability = await _start(
      onResult: (text, isFinal) {
        if (isClosed) return;
        emit(state.copyWith(
          text: text,
          isFinal: isFinal,
          status: isFinal ? VoiceStatus.idle : VoiceStatus.listening,
        ));
      },
      onListeningChanged: (listening) {
        if (isClosed) return;
        if (!listening && state.status == VoiceStatus.listening) {
          emit(state.copyWith(status: VoiceStatus.idle));
        }
      },
      onError: (msg) {
        if (isClosed) return;
        // لا كلام / انتهى الوقت: مش خطأ حقيقي
        final soft = msg.contains('no_match') || msg.contains('speech_timeout');
        emit(state.copyWith(
          status: soft ? VoiceStatus.idle : VoiceStatus.error,
          error: soft ? null : msg,
        ));
      },
    );

    if (isClosed) return;
    if (availability == SttAvailability.permissionDenied) {
      emit(const VoiceInputState(status: VoiceStatus.permissionDenied));
    } else if (availability == SttAvailability.unavailable) {
      emit(const VoiceInputState(status: VoiceStatus.unavailable));
    }
  }

  Future<void> stop() async {
    await _stop();
    if (!isClosed) emit(state.copyWith(status: VoiceStatus.idle));
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}