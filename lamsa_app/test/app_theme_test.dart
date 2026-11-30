import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import 'package:lamsa_app/features/dictionary/data/repositories/hive_sign_favorites_repository.dart';
import 'package:lamsa_app/features/history/data/data/datasources/history_local_datasource.dart';
import 'package:lamsa_app/features/history/data/data/models/history_item_model.dart';
import 'package:lamsa_app/features/history/data/data/repositories/history_repository_impl.dart';
import 'package:lamsa_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:lamsa_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:lamsa_app/features/settings/domain/entities/app_settings.dart';
import 'package:lamsa_app/main.dart';

void main() {
  // لحفظ لقطات للمعاينة: flutter test --dart-define=SHOTS=<folder>
  const shots = String.fromEnvironment('SHOTS');

  testWidgets('زر الوضع الداكن يغيّر الشكل، وصفحة الاسم تحفظ', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    addTearDown(() => AppPalette.isDark = true);
    GoogleFonts.config.allowRuntimeFetching = false;
    // ردود فارغة للقنوات الأصلية (لا نطق ولا اهتزاز في الاختبار).
    for (final name in ['flutter_tts', 'vibration']) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MethodChannel(name), (_) async => null);
    }

    late SettingsRepositoryImpl settings;
    late LamsaApp app;
    await tester.runAsync(() async {
      // نحمّل الخط مسبقاً: خط الاختبار البديل أعرض ويسبب overflow وهمياً.
      for (final w in [
        FontWeight.w400,
        FontWeight.w500,
        FontWeight.w600,
        FontWeight.w700,
        FontWeight.w800,
      ]) {
        GoogleFonts.cairo(fontWeight: w);
      }
      await GoogleFonts.pendingFonts();
      Hive.registerAdapter(HistoryItemAdapter());
      final empty = Uint8List(0);
      final history = HistoryLocalDataSource(
          await Hive.openBox<HistoryItemModel>('h', bytes: empty));
      settings = SettingsRepositoryImpl(
          SettingsLocalDataSource(await Hive.openBox('s', bytes: empty)));
      app = LamsaApp(
        historyRepo: HistoryRepositoryImpl(history),
        settingsRepo: settings,
        initialSettings: const AppSettings(),
        favoritesRepo: HiveSignFavoritesRepository(
            await Hive.openBox('f', bytes: empty)),
      );
    });

    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: app));

    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> shot(String name) async {
      if (shots.isEmpty) return;
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    Future<void> tab(String label) async {
      await tester.tap(find.text(label).last);
      await settle();
    }

    await settle();
    await tab('الإعدادات');
    await shot('settings_dark');
    expect(AppPalette.isDark, true);

    final toggle = find.text('الوضع الداكن');
    await tester.ensureVisible(toggle);
    await settle();
    await tester.tap(toggle);
    await settle();
    expect(AppPalette.isDark, false);
    expect(toggle, findsOneWidget); // نبقى على تبويب الإعدادات بعد التبديل
    expect(Theme.of(tester.element(toggle)).brightness, Brightness.light);
    await shot('settings_light');

    final personal = find.text('إعداداتك الشخصية');
    await tester.ensureVisible(personal);
    await settle();
    await tester.tap(personal);
    await settle();
    await shot('personal_light');
    await tester.enterText(find.byType(TextField), '  سارة ');
    await tester.tap(find.text('حفظ'));
    await settle();
    expect(find.text('سارة'), findsOneWidget);
    expect((await settings.getSettings()).userName, 'سارة');
    expect((await settings.getSettings()).darkMode, false);

    for (final (label, name) in [
      ('صوت', 'voice'),
      ('القاموس', 'dictionary'),
      ('السجل', 'history'),
      ('مباشر', 'live'),
    ]) {
      await tab(label);
      await shot('${name}_light');
    }
    await tester.pumpWidget(const SizedBox());
    await settle();
  });
}
