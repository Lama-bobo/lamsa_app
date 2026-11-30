import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import '../../domain/entities/app_settings.dart';
import '../bloc/settings_bloc.dart';
import '../theme/settings_colors.dart';

/// الإعدادات الشخصية: اسم المستخدم (محفوظ على الجهاز فقط).
class PersonalSettingsPage extends StatefulWidget {
  const PersonalSettingsPage({super.key});

  @override
  State<PersonalSettingsPage> createState() => _PersonalSettingsPageState();
}

class _PersonalSettingsPageState extends State<PersonalSettingsPage> {
  late final TextEditingController _name = TextEditingController(
    text: context.read<SettingsBloc>().state.settings.userName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    context.read<SettingsBloc>().add(SettingsUserNameChanged(_name.text));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        backgroundColor: AppPalette.background,
        title: Text('إعداداتك الشخصية',
            style: GoogleFonts.cairo(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _name,
              maxLength: AppSettings.maxUserNameLength,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              style: GoogleFonts.cairo(color: AppPalette.textPrimary),
              decoration: InputDecoration(
                labelText: 'اسمك',
                helperText: 'يُحفظ على جهازك فقط',
                filled: true,
                fillColor: SettingsColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppPalette.cyan,
                foregroundColor: AppPalette.onAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text('حفظ',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}
