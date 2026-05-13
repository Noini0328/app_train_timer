// lib/models/timer_controller.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'timer_entry.dart';

enum TimerState { idle, running, paused, finished }

class TimerController extends ChangeNotifier {
  // Settings
  List<TimerEntry> timerEntries = [
    TimerEntry(id: '1', minutes: 0, seconds: 30),
  ];
  int? repeatCount; // null = infinite

  // Runtime state
  TimerState state = TimerState.idle;
  int currentRound = 1;
  int currentEntryIndex = 0;
  int remainingSeconds = 0;

  Timer? _ticker;

  // Callbacks
  Function(int round, bool isStart)? onBeep;
  Function()? onFinished;

  int get totalRounds => repeatCount ?? 0; // 0 = infinite

  bool get isInfinite => repeatCount == null;

  String get remainingDisplay {
    final m = remainingSeconds ~/ 60;
    final s = remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void start() {
    if (timerEntries.isEmpty) return;
    if (state == TimerState.paused) {
      _resume();
      return;
    }
    currentRound = 1;
    currentEntryIndex = 0;
    remainingSeconds = timerEntries[0].totalSeconds;
    state = TimerState.running;

    // Fire start beep
    onBeep?.call(currentRound, true);
    _startTicker();
    notifyListeners();
  }

  void _resume() {
    state = TimerState.running;
    _startTicker();
    notifyListeners();
  }

  void pause() {
    _ticker?.cancel();
    state = TimerState.paused;
    notifyListeners();
  }

  void stop() {
    _ticker?.cancel();
    state = TimerState.idle;
    currentRound = 1;
    currentEntryIndex = 0;
    remainingSeconds = timerEntries.isNotEmpty ? timerEntries[0].totalSeconds : 0;
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (remainingSeconds > 0) {
      remainingSeconds--;
      notifyListeners();
    } else {
      _onEntryComplete();
    }
  }

  void _onEntryComplete() {
    // Move to next entry
    if (currentEntryIndex < timerEntries.length - 1) {
      currentEntryIndex++;
      remainingSeconds = timerEntries[currentEntryIndex].totalSeconds;
      onBeep?.call(currentRound, false); // interval beep
      notifyListeners();
    } else {
      // All entries done for this round
      currentEntryIndex = 0;
      final nextRound = currentRound + 1;

      if (!isInfinite && nextRound > repeatCount!) {
        // Done
        _ticker?.cancel();
        state = TimerState.finished;
        onBeep?.call(currentRound, false); // finish beep
        onFinished?.call();
        notifyListeners();
      } else {
        currentRound = nextRound;
        remainingSeconds = timerEntries[0].totalSeconds;
        onBeep?.call(currentRound, true); // round start beep
        notifyListeners();
      }
    }
  }

  void addEntry() {
    timerEntries.add(TimerEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      minutes: 0,
      seconds: 30,
    ));
    notifyListeners();
  }

  void removeEntry(String id) {
    if (timerEntries.length <= 1) return;
    timerEntries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void updateEntry(String id, int minutes, int seconds) {
    final idx = timerEntries.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      timerEntries[idx] = timerEntries[idx].copyWith(
        minutes: minutes,
        seconds: seconds,
      );
    }
    notifyListeners();
  }

  void setRepeatCount(int? count) {
    repeatCount = count;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
