import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/dictionary/data/repositories/mock_sign_dictionary_repository.dart';
import 'package:lamsa_app/features/dictionary/presentation/bloc/dictionary_bloc.dart';
import 'package:lamsa_app/features/home/screens/home_shell_screen.dart';
import 'package:lamsa_app/features/live_translation/data/repositories/mock_hand_tracking_repository.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/live_translation_bloc.dart';
import 'package:lamsa_app/features/reverse_translation/data/repositories/mock_speech_recognition_repository.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/bloc/reverse_translation_bloc.dart';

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
  runApp(const LamsaApp());
}

class LamsaApp extends StatelessWidget {
  const LamsaApp({super.key});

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