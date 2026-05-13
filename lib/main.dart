// lib/main.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'models/timer_controller.dart';
import 'services/sound_service.dart';
import 'screens/running_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    ChangeNotifierProvider(
      create: (_) => TimerController(),
      child: const KeikoTimerApp(),
    ),
  );
}

class KeikoTimerApp extends StatelessWidget {
  const KeikoTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '稽古タイマー',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0F14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF64B5F6),
          surface: Color(0xFF161920),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0; // 0=timer, 1=settings
  late SoundService _sound;
  OverlayEntry? _toastEntry;

  @override
  void initState() {
    super.initState();
    _sound = SoundService();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = context.read<TimerController>();
      ctrl.onBeep = _handleBeep;
      ctrl.onFinished = _handleFinished;
    });
  }

  void _handleBeep(int round, bool isStart) {
    if (isStart) {
      _sound.playStart();
      _showToast('$round 本目　開始！', const Color(0xFF64B5F6));
    } else {
      _sound.playInterval();
    }
  }

  void _handleFinished() {
    _sound.playFinish();
    _showToast('終了！お疲れ様でした', const Color(0xFF81C784));
    // Navigate to timer tab
    if (_tab != 0) setState(() => _tab = 0);
  }

  void _showToast(String message, Color color) {
    _toastEntry?.remove();
    _toastEntry = OverlayEntry(
      builder: (_) => _Toast(message: message, color: color),
    );
    Overlay.of(context).insert(_toastEntry!);
    Timer(const Duration(seconds: 2), () {
      _toastEntry?.remove();
      _toastEntry = null;
    });
  }

  @override
  void dispose() {
    _sound.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<TimerController>();
    final isRunning = ctrl.state == TimerState.running ||
        ctrl.state == TimerState.paused;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(
              tab: _tab,
              onTabChanged: (t) => setState(() => _tab = t),
              isRunning: isRunning,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _tab == 0
                    ? isRunning
                        ? const RunningScreen(key: ValueKey('running'))
                        : _IdleScreen(key: const ValueKey('idle'))
                    : const SettingsScreen(key: ValueKey('settings')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onTabChanged;
  final bool isRunning;

  const _AppBar({
    required this.tab,
    required this.onTabChanged,
    required this.isRunning,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          // Logo/Title
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '稽古タイマー',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'KEIKO TIMER',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 9,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          //const Spacer(),
          const SizedBox(width: 12),
          if (!isRunning)
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.all(3),
              child: Row(
                children: [
                  _TabBtn(
                    label: 'Timer',
                    icon: Icons.timer_outlined,
                    selected: tab == 0,
                    onTap: () => onTabChanged(0),
                  ),
                  _TabBtn(
                    label: '設定',
                    icon: Icons.tune_rounded,
                    selected: tab == 1,
                    onTap: () => onTabChanged(1),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TabBtn({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF64B5F6).withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 16,
                color: selected ? const Color(0xFF64B5F6) : Colors.white38),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFF64B5F6) : Colors.white38,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdleScreen extends StatelessWidget {
  const _IdleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<TimerController>();
    final isInfinite = ctrl.isInfinite;
    final totalEntries = ctrl.timerEntries.length;
    final totalTime = ctrl.timerEntries.fold(0, (s, e) => s + e.totalSeconds);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Summary
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              _SummaryRow(
                icon: Icons.repeat_rounded,
                label: '本数',
                value: isInfinite ? '無限' : '${ctrl.repeatCount} 本',
              ),
              const SizedBox(height: 12),
              _SummaryRow(
                icon: Icons.timer_outlined,
                label: 'タイマー数',
                value: '$totalEntries 個',
              ),
              const SizedBox(height: 12),
              _SummaryRow(
                icon: Icons.access_time_rounded,
                label: '1周の時間',
                value: _formatSec(totalTime),
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),
        // Start button
        GestureDetector(
          onTap: () => context.read<TimerController>().start(),
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF64B5F6), Color(0xFF1565C0)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF64B5F6).withOpacity(0.4),
                  blurRadius: 32,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_arrow_rounded, color: Colors.white, size: 52),
                SizedBox(height: 2),
                Text(
                  'スタート',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatSec(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    if (m > 0) return '$m 分 $sec 秒';
    return '$sec 秒';
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white38, size: 18),
        const SizedBox(width: 10),
        Text(label,
            style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 14)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _Toast extends StatelessWidget {
  final String message;
  final Color color;

  const _Toast({required this.message, required this.color});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 60,
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D25),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: color.withOpacity(0.5), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 20,
                )
              ],
            ),
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
