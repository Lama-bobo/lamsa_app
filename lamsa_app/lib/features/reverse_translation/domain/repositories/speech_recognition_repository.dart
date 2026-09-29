import 'package:lamsa_app/features/reverse_translation/domain/entities/speech_recognition_result.dart';

abstract interface class SpeechRecognitionRepository {
  /// يبدأ الاستماع ويبثّ نتائج جزئية ثم نتيجة نهائية واحدة (isFinal == true).
  Stream<SpeechRecognitionResult> startListening();

  Future<void> stopListening();
}