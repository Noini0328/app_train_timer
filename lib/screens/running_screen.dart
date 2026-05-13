// lib/screens/running_screen.dart

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/timer_controller.dart';

class RunningScreen extends StatelessWidget {
  const RunningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<TimerController>();
    final isInfinite = ctrl.isInfinite;
    final round = ctrl.currentRound;
    final total = ctrl.repeatCount;

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height - 120,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            // Round indicator
            _RoundBadge(round: round, total: total, isInfinite: isInfinite),
            const SizedBox(height: 24),
            // Progress ring + time
            _ProgressRing(ctrl: ctrl),
            const SizedBox(height: 12),
            // Entry label
            if (ctrl.timerEntries.length > 1)
              Text(
                'タイマー ${ctrl.currentEntryIndex + 1} / ${ctrl.timerEntries.length}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 15,
                ),
              )
            else
              const SizedBox.shrink(),
            const SizedBox(height: 28),
            // Controls
            _Controls(ctrl: ctrl),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _RoundBadge extends StatelessWidget {
  final int round;
  final int? total;
  final bool isInfinite;

  const _RoundBadge(
      {required this.round, required this.total, required this.isInfinite});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isInfinite ? '∞' : '$round / $total',
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 18,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$round 本目',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _ProgressRing extends StatelessWidget {
  final TimerController ctrl;
  const _ProgressRing({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final entry = ctrl.timerEntries.isNotEmpty
        ? ctrl.timerEntries[ctrl.currentEntryIndex]
        : null;
    final total = entry?.totalSeconds ?? 1;
    final progress = total > 0 ? ctrl.remainingSeconds / total : 0.0;

    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ring
          CustomPaint(
            size: const Size(220, 220),
            painter: _RingPainter(progress: progress.toDouble()),
          ),
          // Time display
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ctrl.remainingDisplay,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 52,
                  fontWeight: FontWeight.w200,
                  letterSpacing: 3,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                '残り時間',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 13,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const strokeWidth = 8.0;

    // Background ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withOpacity(0.1)
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    // Progress arc
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      Paint()
        ..color = _progressColor(progress)
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  Color _progressColor(double p) {
    if (p > 0.5) return const Color(0xFF64B5F6);
    if (p > 0.2) return const Color(0xFFFFB74D);
    return const Color(0xFFEF5350);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

class _Controls extends StatelessWidget {
  final TimerController ctrl;
  const _Controls({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final isPaused = ctrl.state == TimerState.paused;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Pause / Resume
        _ControlButton(
          icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
          label: isPaused ? '再開' : '一時停止',
          color: const Color(0xFF64B5F6),
          onTap: isPaused ? ctrl.start : ctrl.pause,
        ),
        const SizedBox(width: 24),
        // Stop
        _ControlButton(
          icon: Icons.stop_rounded,
          label: '停止',
          color: const Color(0xFFEF5350),
          onTap: () {
            ctrl.stop();
          },
        ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.5), width: 1.5),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(color: color, fontSize: 13, letterSpacing: 1)),
        ],
      ),
    );
  }
}
