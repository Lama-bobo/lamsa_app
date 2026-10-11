import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/dictionary/data/repositories/mock_sign_dictionary_repository.dart';
import 'package:lamsa_app/features/dictionary/presentation/bloc/dictionary_bloc.dart';
import 'package:lamsa_app/features/history/data/data/datasources/history_local_datasource.dart';
import 'package:lamsa_app/features/history/data/data/models/history_item_model.dart';
import 'package:lamsa_app/features/history/data/data/repositories/history_repository_impl.dart';
import 'package:lamsa_app/features/history/domain/usecases/history_usecases.dart';
import 'package:lamsa_app/features/history/presentation/bloc/history_bloc.dart';
import 'package:lamsa_app/features/home/screens/home_shell_screen.dart';
import 'package:lamsa_app/features/live_translation/data/repositories/mock_hand_tracking_repository.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/live_translation_bloc.dart';
import 'package:lamsa_app/features/reverse_translation/data/repositories/mock_speech_recognition_repository.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/bloc/reverse_translation_bloc.dart';
// ===== الإعدادات =====
import 'package:lamsa_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:lamsa_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:lamsa_app/features/settings/domain/usecases/settings_usecases.dart';
import 'package:lamsa_app/features/settings/presentation/bloc/settings_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  await historyLocal.seedIfEmpty(); // بيانات تجريبية، احذفيها لاحقاً
  final historyRepo = HistoryRepositoryImpl(historyLocal);

  // الإعدادات
  final settingsBox = await Hive.openBox(SettingsLocalDataSource.boxName);
  final settingsRepo =
      SettingsRepositoryImpl(SettingsLocalDataSource(settingsBox));

  runApp(LamsaApp(historyRepo: historyRepo, settingsRepo: settingsRepo));
}

class LamsaApp extends StatelessWidget {
  final HistoryRepositoryImpl historyRepo;
  final SettingsRepositoryImpl settingsRepo;
  const LamsaApp({
    super.key,
    required this.historyRepo,
    required this.settingsRepo,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'لَمسَة',
      theme: _buildTheme(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => LiveTranslationBloc(
              repository: const MockHandTrackingRepository(),
            )..add(const LiveTranslationStarted()),
          ),
          BlocProvider(
            create: (_) => ReverseTranslationBloc(
              repository: MockSpeechRecognitionRepository(),
            ),
          ),
          BlocProvider(
            create: (_) => DictionaryBloc(
              repository: const MockSignDictionaryRepository(),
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
            )..add(const SettingsStarted()),
          ),
        ],
        child: const HomeShellScreen(),
      ),
    );
  }

  ThemeData _buildTheme() {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.cyan,
        surface: AppColors.background,
      ),
    );
    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
    );
  }
}