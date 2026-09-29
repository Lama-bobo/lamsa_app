import 'package:equatable/equatable.dart';

/// نتيجة جزئية أو نهائية من محرك تحويل الصوت إلى نص.
class SpeechRecognitionResult extends Equatable {
  const SpeechRecognitionResult({
    required this.text,
    required this.isFinal,
  });

  final String text;
  final bool isFinal;

  @override
  List<Object?> get props => [text, isFinal];
}