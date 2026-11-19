import 'package:flutter/material.dart';
import '../theme/history_colors.dart';

class EmergencyCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color startColor;
  final Color endColor;
  final Color accent;
  final VoidCallback onSpeak;

  const EmergencyCard({
    super.key,
    required this.icon,
    required this.text,
    required this.startColor,
    required this.endColor,
    required this.accent,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSpeak,
      child: Container(
        height: 130,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [startColor, endColor], begin: Alignment.topRight, end: Alignment.bottomLeft),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 20),
            const Spacer(),
            Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
            const Text('اضغط للنطق فوراً',
                style: TextStyle(fontSize: 10, color: HistoryColors.textMuted)),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                width: 32,
                height: 32,
                decoration:
                    const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.volume_up_rounded, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}