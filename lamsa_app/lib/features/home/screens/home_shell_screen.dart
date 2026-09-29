import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/home/presentation/cubit/home_nav_cubit.dart';

import 'package:lamsa_app/features/home/screens/placeholder_tab_screen.dart';
import 'package:lamsa_app/features/home/widgets/lamsa_bottom_nav_bar.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/screens/live_translation_screen.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/screens/reverse_translation_screen.dart';
import 'package:lamsa_app/features/dictionary/presentation/screens/dictionary_screen.dart';
class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeNavCubit(),
      child: const _HomeShellView(),
    );
  }
}

class _HomeShellView extends StatelessWidget {
  const _HomeShellView();

  Widget _buildTab(HomeTab tab) {
    return switch (tab) {
      HomeTab.live => const LiveTranslationScreen(),
            HomeTab.voice => const ReverseTranslationScreen(),
           HomeTab.dictionary => const DictionaryScreen(),
      HomeTab.history => const PlaceholderTabScreen(
          title: 'السجل والمفضلة',
          icon: Icons.history_rounded,
          description: 'ترجماتك السابقة وعبارات الطوارئ السريعة.\nقريباً.',
        ),
      HomeTab.settings => const PlaceholderTabScreen(
          title: 'الإعدادات والوصول الشامل',
          icon: Icons.settings_rounded,
          description: 'سرعة النطق، الاهتزاز التكتيكي، والوضع عالي التباين.\nقريباً.',
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          BlocBuilder<HomeNavCubit, HomeTab>(
            builder: (context, tab) => _buildTab(tab),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BlocBuilder<HomeNavCubit, HomeTab>(
                  builder: (context, tab) => LamsaBottomNavBar(
                    currentTab: tab,
                    onTabSelected: context.read<HomeNavCubit>().select,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}