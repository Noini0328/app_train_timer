// lib/screens/settings_screen.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timer_controller.dart';
import '../widgets/timer_entry_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<TimerController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          // Round count setting
          _SectionHeader(label: '本数設定'),
          _RoundCountPicker(ctrl: ctrl),
          const SizedBox(height: 24),
          // Timer entries
          _SectionHeader(label: 'タイマー設定'),
          ...ctrl.timerEntries.asMap().entries.map((e) {
            final idx = e.key;
            final entry = e.value;
            return TimerEntryCard(
              entry: entry,
              index: idx,
              canDelete: ctrl.timerEntries.length > 1,
              onChanged: (m, s) => ctrl.updateEntry(entry.id, m, s),
              onDelete: () => ctrl.removeEntry(entry.id),
            );
          }),
          const SizedBox(height: 12),
          // Add timer button
          Center(
            child: TextButton.icon(
              onPressed: ctrl.addEntry,
              icon: const Icon(Icons.add_circle_outline, color: Color(0xFF64B5F6)),
              label: const Text(
                'タイマーを追加',
                style: TextStyle(
                  color: Color(0xFF64B5F6),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white.withOpacity(0.45),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
    );
  }
}

class _RoundCountPicker extends StatefulWidget {
  final TimerController ctrl;
  const _RoundCountPicker({required this.ctrl});

  @override
  State<_RoundCountPicker> createState() => _RoundCountPickerState();
}

class _RoundCountPickerState extends State<_RoundCountPicker> {
  static const int _infiniteIndex = 0;
  static const int _maxRounds = 100;

  late FixedExtentScrollController _scrollController;

  int get _currentIndex {
    if (widget.ctrl.isInfinite) return _infiniteIndex;
    return (widget.ctrl.repeatCount ?? 1).clamp(1, _maxRounds);
  }

  @override
  void initState() {
    super.initState();
    _scrollController = FixedExtentScrollController(initialItem: _currentIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onChanged(int idx) {
    if (idx == _infiniteIndex) {
      widget.ctrl.setRepeatCount(null);
    } else {
      widget.ctrl.setRepeatCount(idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: CupertinoPicker(
              scrollController: _scrollController,
              itemExtent: 44,
              selectionOverlay: CupertinoPickerDefaultSelectionOverlay(
                background: const Color(0xFF64B5F6).withOpacity(0.1),
              ),
              onSelectedItemChanged: _onChanged,
              children: [
                // index 0 = infinite
                const Center(
                  child: Text(
                    '∞ 無限',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64B5F6),
                    ),
                  ),
                ),
                // index 1..maxRounds
                ...List.generate(
                  _maxRounds,
                  (i) => Center(
                    child: Text(
                      '${i + 1} 本',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
