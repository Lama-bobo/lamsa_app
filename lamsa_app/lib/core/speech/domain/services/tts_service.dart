abstract class TtsService {
  /// [rate] بمقياس التطبيق: 1.0 = السرعة العادية.
  /// [onSpeaking] يُستدعى بـ true عند بدء نطق هذا النص و false عند انتهائه.
  Future<void> speak(
    String text, {
    required double rate,
    void Function(bool isSpeaking)? onSpeaking,
  });
  Future<void> stop();
}
