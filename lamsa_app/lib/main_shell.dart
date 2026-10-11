import 'package:flutter/material.dart';
import 'package:lamsa_app/features/dictionary/presentation/screens/dictionary_screen.dart';
import 'package:lamsa_app/features/history/presentation/pages/history_page.dart';
import 'package:lamsa_app/features/history/presentation/widgets/lamsa_bottom_nav.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/screens/live_translation_screen.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/screens/reverse_translation_screen.dart';
import 'package:lamsa_app/features/settings/presentation/pages/settings_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 3; // 3 = السجل

  // الترتيب نفس ترتيب الشريط: مباشر، صوت، القاموس، السجل، الإعدادات
  final List<Widget> _pages = const [
    LiveTranslationScreen(),
    ReverseTranslationScreen(),
    DictionaryScreen(),
    HistoryPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: SafeArea(
        child: LamsaBottomNav(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}