import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _progress;
  late Animation<double> _logoFade;
  late Animation<double> _fillFade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));

    _logoFade = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.2, curve: Curves.easeIn)),
    );
    _progress = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.15, 0.7, curve: Curves.easeInOut)),
    );
    _fillFade = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.3, 0.7, curve: Curves.easeIn)),
    );
    _ctrl.forward();
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 400), widget.onComplete);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            return Opacity(
              opacity: _logoFade.value,
              child: SizedBox(
                width: 160,
                height: 160,
                child: CustomPaint(
                  painter: _LogoPainter(
                    progress: _progress.value,
                    fillOpacity: _fillFade.value,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final double progress;
  final double fillOpacity;
  _LogoPainter({required this.progress, required this.fillOpacity});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 - 4; // 접시 중심 살짝 위
    final outerR = size.width / 2 - 8;
    final innerR = outerR * 0.62;

    // --- 접시 바깥 원 (배경 트랙) ---
    final trackPaint = Paint()
      ..color = AppColors.divider
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(cx, cy), outerR, trackPaint);

    // --- 접시 바깥 원 (프로그레스) ---
    final progressPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: outerR),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );

    // --- 접시 안쪽 채워지는 원 ---
    final fillPaint = Paint()
      ..color = AppColors.primary.withAlpha((fillOpacity * 60).round())
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), innerR * fillOpacity.clamp(0.3, 1.0), fillPaint);

    // --- 포크 (오른쪽 아래) ---
    final forkPaint = Paint()
      ..color = AppColors.primary.withAlpha((progress * 255).round().clamp(0, 255))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // 포크 위치: 접시 오른쪽 아래
    final forkCx = cx + outerR * 0.65;
    final forkCy = cy + outerR * 0.65;

    // 포크 손잡이
    canvas.drawLine(
      Offset(forkCx - 6, forkCy + 16),
      Offset(forkCx + 2, forkCy - 4),
      forkPaint,
    );
    // 포크 갈래 3개
    for (final dx in [-5.0, 0.0, 5.0]) {
      canvas.drawLine(
        Offset(forkCx + dx, forkCy - 4),
        Offset(forkCx + dx - 2, forkCy - 16),
        forkPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) =>
      old.progress != progress || old.fillOpacity != fillOpacity;
}
