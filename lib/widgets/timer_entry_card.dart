// lib/widgets/timer_entry_card.dart

import 'package:flutter/material.dart';
import '../models/timer_entry.dart';
import 'drum_roll_picker.dart';

class TimerEntryCard extends StatelessWidget {
  final TimerEntry entry;
  final int index;
  final bool canDelete;
  final Function(int minutes, int seconds) onChanged;
  final VoidCallback onDelete;

  const TimerEntryCard({
    super.key,
    required this.entry,
    required this.index,
    required this.canDelete,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            // Index badge
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: _entryColor(index).withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: _entryColor(index), width: 1.5),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: _entryColor(index),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Picker — takes remaining space
            Expanded(
              child: DrumRollTimePicker(
                initialMinutes: entry.minutes,
                initialSeconds: entry.seconds,
                onMinutesChanged: (m) => onChanged(m, entry.seconds),
                onSecondsChanged: (s) => onChanged(entry.minutes, s),
              ),
            ),
            // Delete button
            if (canDelete)
              GestureDetector(
                onTap: onDelete,
                child: const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.remove_circle_outline,
                      color: Colors.red, size: 20),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _entryColor(int idx) {
    const colors = [
      Color(0xFF64B5F6),
      Color(0xFF81C784),
      Color(0xFFFFB74D),
      Color(0xFFE57373),
      Color(0xFFBA68C8),
    ];
    return colors[idx % colors.length];
  }
}
