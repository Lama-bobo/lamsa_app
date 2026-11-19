enum SttAvailability { ready, permissionDenied, unavailable }

abstract class SttService {
  /// يطلب إذن الميكروفون ويجهّز المحرك
  Future<SttAvailability> initialize();

  Future<void> startListening({
    required void Function(String text, bool isFinal) onResult,
    void Function(bool isListening)? onListeningChanged,
    void Function(String message)? onError,
  });

  Future<void> stopListening();
  bool get isListening;
}