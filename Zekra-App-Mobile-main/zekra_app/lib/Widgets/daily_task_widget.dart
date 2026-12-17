import 'package:flutter/material.dart';
import '../Models/daily_task_zekr_model.dart';
class DailyTask extends StatelessWidget {
  final DailyTaskModel task;
  final ValueChanged<bool?> onChanged;

  const DailyTask({
    super.key,
    required this.task,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1F5F4A), // أخضر إسلامي
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Checkbox(
              value: task.isDone,
              onChanged: onChanged,
              activeColor: const Color(0xFFD4AF37), // ذهبي
              checkColor: Colors.black,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                task.name,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontFamily: 'Amiri', // خط عربي
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
