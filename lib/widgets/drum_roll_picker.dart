// lib/widgets/drum_roll_picker.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DrumRollTimePicker extends StatefulWidget {
  final int initialMinutes;
  final int initialSeconds;
  final ValueChanged<int> onMinutesChanged;
  final ValueChanged<int> onSecondsChanged;

  const DrumRollTimePicker({
    super.key,
    required this.initialMinutes,
    required this.initialSeconds,
    required this.onMinutesChanged,
    required this.onSecondsChanged,
  });

  @override
  State<DrumRollTimePicker> createState() => _DrumRollTimePickerState();
}

class _DrumRollTimePickerState extends State<DrumRollTimePicker> {
  late FixedExtentScrollController _minuteController;
  late FixedExtentScrollController _secondController;

  @override
  void initState() {
    super.initState();
    _minuteController =
        FixedExtentScrollController(initialItem: widget.initialMinutes);
    _secondController =
        FixedExtentScrollController(initialItem: widget.initialSeconds);
  }

  @override
  void dispose() {
    _minuteController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildPicker(
            controller: _minuteController,
            itemCount: 60,
            label: '分',
            onChanged: widget.onMinutesChanged,
          ),
          const SizedBox(width: 4),
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Text(':', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white70)),
          ),
          const SizedBox(width: 4),
          _buildPicker(
            controller: _secondController,
            itemCount: 60,
            label: '秒',
            onChanged: widget.onSecondsChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildPicker({
    required FixedExtentScrollController controller,
    required int itemCount,
    required String label,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 10, color: Colors.white60, letterSpacing: 1)),
        const SizedBox(height: 1),
        SizedBox(
          width: 64,
          height: 56,
          child: CupertinoPicker(
            scrollController: controller,
            itemExtent: 30,
            selectionOverlay: CupertinoPickerDefaultSelectionOverlay(
              background: Colors.white.withOpacity(0.08),
            ),
            onSelectedItemChanged: onChanged,
            children: List.generate(
              itemCount,
              (i) => Center(
                child: Text(
                  i.toString().padLeft(2, '0'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
