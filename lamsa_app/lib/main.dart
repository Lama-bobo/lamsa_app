import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
// ===== الصوت =====
import 'package:lamsa_app/core/speech/data/flutter_tts_service.dart';
import 'package:lamsa_app/core/speech/data/speech_to_text_service_impl.dart';
import 'package:lamsa_app/core/speech/domain/services/stt_service.dart';
import 'package:lamsa_app/core/speech/domain/services/tts_service.dart';

import 'package:lamsa_app/core/speech/presentation/voice_input_cubit.dart';
import 'package:lamsa_app/core/speech/usecases/speech_usecases.dart';
import 'package:lamsa_app/features/dictionary/data/repositories/mock_sign_dictionary_repository.dart';
import 'package:lamsa_app/features/dictionary/data/repositories/hive_sign_favorites_repository.dart';
import 'package:lamsa_app/features/dictionary/domain/repositories/sign_favorites_repository.dart';
import 'package:lamsa_app/features/settings/domain/entities/app_settings.dart';
import 'package:lamsa_app/features/dictionary/presentation/bloc/dictionary_bloc.dart';
import 'package:lamsa_app/features/history/data/data/datasources/history_local_datasource.dart';
import 'package:lamsa_app/features/history/data/data/models/history_item_model.dart';
import 'package:lamsa_app/features/history/data/data/repositories/history_repository_impl.dart';
import 'package:lamsa_app/features/history/domain/usecases/history_usecases.dart';
import 'package:lamsa_app/features/history/presentation/bloc/history_bloc.dart';
import 'package:lamsa_app/features/home/screens/home_shell_screen.dart';
import 'package:lamsa_app/features/live_translation/data/repositories/camera_hand_tracking_repository.dart';
import 'package:lamsa_app/features/live_translation/data/repositories/mock_hand_tracking_repository.dart';
import 'package:lamsa_app/features/live_translation/domain/repositories/hand_tracking_repository.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/live_translation_bloc.dart';
import 'package:lamsa_app/features/reverse_translation/data/repositories/stt_speech_recognition_repository.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/bloc/reverse_translation_bloc.dart';
// ===== الإعدادات =====
import 'package:lamsa_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:lamsa_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:lamsa_app/features/settings/domain/usecases/settings_usecases.dart';
import 'package:lamsa_app/features/settings/presentation/bloc/settings_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.backgroundDeep,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // ===== تجهيز Hive =====
  await Hive.initFlutter();

  // السجل (لازم تسجيل الـ Adapter قبل فتح الـ Box)
  Hive.registerAdapter(HistoryItemAdapter());
  final box =
      await Hive.openBox<HistoryItemModel>(HistoryLocalDataSource.boxName);
  final historyLocal = HistoryLocalDataSource(box);
  final historyRepo = HistoryRepositoryImpl(historyLocal);

  // الإعدادات
  final settingsBox = await Hive.openBox(SettingsLocalDataSource.boxName);
  final settingsRepo =
      SettingsRepositoryImpl(SettingsLocalDataSource(settingsBox));

  final initialSettings = await settingsRepo.getSettings();

  // مفضلة القاموس
  final favoritesBox = await Hive.openBox(HiveSignFavoritesRepository.boxName);

  runApp(LamsaApp(
    historyRepo: historyRepo,
    settingsRepo: settingsRepo,
    initialSettings: initialSettings,
    favoritesRepo: HiveSignFavoritesRepository(favoritesBox),
  ));
}

class LamsaApp extends StatelessWidget {
  final HistoryRepositoryImpl historyRepo;
  final SettingsRepositoryImpl settingsRepo;
  final AppSettings initialSettings;
  final SignFavoritesRepository favoritesRepo;
  const LamsaApp({
    super.key,
    required this.historyRepo,
    required this.settingsRepo,
    required this.initialSettings,
    required this.favoritesRepo,
  });

  /// مفتاح ثابت: بيخلّي التطبيق يحافظ على حالته (التبويب والكاميرا...)
  /// لما نشغّل/نطفّي فلتر التباين العالي.
  static final GlobalKey _appContentKey = GlobalKey();

  /// مصفوفة تباين: بتفتّح الألوان الفاتحة وبتغمّق الخلفيات.
  /// (جرّبي تغيير 1.35 و -20 لو بدك أقوى أو أخف)
  static const List<double> _highContrastMatrix = [
    1.35, 0, 0, 0, -20, //
    0, 1.35, 0, 0, -20, //
    0, 0, 1.35, 0, -20, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // ===== خدمات الصوت =====
        RepositoryProvider<TtsService>(create: (_) => FlutterTtsService()),
        // ===== تتبع اليد: MediaPipe حقيقي على أندرويد، ومحاكاة على غيره =====
        RepositoryProvider<HandTrackingRepository>(
          create: (_) => Platform.isAndroid
              ? CameraHandTrackingRepository()
              : const MockHandTrackingRepository(),
        ),
        RepositoryProvider<SttService>(create: (_) => SpeechToTextServiceImpl()),
        RepositoryProvider<SpeakText>(
          create: (ctx) => SpeakText(
            tts: ctx.read<TtsService>(),
            settings: settingsRepo,
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (ctx) => LiveTranslationBloc(
              repository: ctx.read<HandTrackingRepository>(),
              settings: settingsRepo,
              speakText: ctx.read<SpeakText>(),
            ),
          ),
          // ===== الترجمة الصوتية: الميكروفون الحقيقي =====
          BlocProvider(
            create: (ctx) => ReverseTranslationBloc(
              repository: SttSpeechRecognitionRepository(ctx.read<SttService>()),
              speakText: ctx.read<SpeakText>(),
            ),
          ),
          BlocProvider(
            create: (_) => DictionaryBloc(
              repository: const MockSignDictionaryRepository(),
              favorites: favoritesRepo,
            )..add(const DictionaryStarted()),
          ),
          // ===== بلوك السجل =====
          BlocProvider(
            create: (_) => HistoryBloc(
              getHistory: GetHistory(historyRepo),
              addHistoryItem: AddHistoryItem(historyRepo),
              toggleFavorite: ToggleFavorite(historyRepo),
              clearHistory: ClearHistory(historyRepo),
            )..add(HistoryStarted()),
          ),
          // ===== بلوك الإعدادات =====
          BlocProvider(
            create: (_) => SettingsBloc(
              getSettings: GetSettings(settingsRepo),
              saveSettings: SaveSettings(settingsRepo),
              initial: initialSettings,
            )..add(const SettingsStarted()),
          ),
          // ===== الإدخال الصوتي (الميكروفون) =====
          BlocProvider(
            create: (ctx) => VoiceInputCubit(
              startListening: StartListening(ctx.read<SttService>()),
              stopListening: StopListening(ctx.read<SttService>()),
            ),
          ),
        ],
        child: BlocBuilder<SettingsBloc, SettingsState>(
          buildWhen: (prev, curr) =>
              prev.settings.highContrast != curr.settings.highContrast ||
              prev.settings.darkMode != curr.settings.darkMode,
          builder: (context, settingsState) {
            AppPalette.isDark = settingsState.settings.darkMode;
            final highContrast = settingsState.settings.highContrast;

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'لَمسَة',
              theme: _buildTheme(),
              builder: (context, child) {
                final content = KeyedSubtree(
                  key: _appContentKey,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
                if (!highContrast) return content;
                return ColorFiltered(
                  colorFilter: const ColorFilter.matrix(_highContrastMatrix),
                  child: content,
                );
              },
              home: const HomeShellScreen(),
            );
          },
        ),
      ),
    );
  }

  ThemeData _buildTheme() {
    final isDark = AppPalette.isDark;
    final base = ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: AppPalette.background,
      colorScheme:
          (isDark ? const ColorScheme.dark() : const ColorScheme.light())
              .copyWith(
        primary: AppPalette.cyan,
        surface: AppPalette.background,
      ),
    );
    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(
        bodyColor: AppPalette.textPrimary,
        displayColor: AppPalette.textPrimary,
      ),
    );
  }
}
