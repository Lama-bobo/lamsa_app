
import 'package:flutter_test/flutter_test.dart';
import 'package:lamsa_app/features/settings/domain/entities/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('القيم الافتراضية صحيحة', () {
      const s = AppSettings();
      expect(s.speechRate, 1.0);
      expect(s.darkMode, true);
      expect(s.hapticEnabled, true);
      expect(s.highContrast, false);
    });

    test('copyWith بيغيّر القيمة المطلوبة فقط', () {
      const s = AppSettings();
      final changed = s.copyWith(highContrast: true);
      expect(changed.highContrast, true);
      expect(changed.speechRate, 1.0);
      expect(changed.darkMode, true);
    });
  });
}