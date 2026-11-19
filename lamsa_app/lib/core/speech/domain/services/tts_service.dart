abstract class TtsService {
  /// [rate] بمقياس التطبيق: 1.0 = السرعة العادية
  Future<void> speak(String text, {required double rate});
  Future<void> stop();
}