import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/arena_theme.dart';

/// Animated "AR" brand splash overlay displayed when entering the app.
class ArIntroOverlay extends StatefulWidget {
  const ArIntroOverlay({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<ArIntroOverlay> createState() => _ArIntroOverlayState();
}

class _ArIntroOverlayState extends State<ArIntroOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && !_completed) {
          _completed = true;
          widget.onFinished();
        }
      })
      ..forward();
  }

  void _skip() {
    if (_completed) return;
    _completed = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: _skip,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;

          // Fade out smoothly during the last 22% of the animation.
          final exitOpacity = t < 0.78
              ? 1.0
              : (1.0 - ((t - 0.78) / 0.22)).clamp(0.0, 1.0);
          final exitScale =
              t < 0.78 ? 1.0 : 1.0 + ((t - 0.78) / 0.22) * 0.08;

          final drawProgress = Curves.easeOutCubic.transform(
            (t / 0.48).clamp(0.0, 1.0),
          );
          final ringProgress = Curves.easeOutBack.transform(
            ((t - 0.05) / 0.45).clamp(0.0, 1.0),
          );
          final textProgress = Curves.easeOutCubic.transform(
            ((t - 0.34) / 0.28).clamp(0.0, 1.0),
          );
          final glowPulse = sin(t * pi * 2.5) * 0.5 + 0.5;

          return Opacity(
            opacity: exitOpacity,
            child: Transform.scale(
              scale: exitScale,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  color: p.bgBase.withOpacity(p.isDark ? 0.94 : 0.92),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Soft corner ambient glows
                      Center(
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                p.xColor.withOpacity(0.18 + 0.1 * glowPulse),
                                p.oColor.withOpacity(0.10),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 176,
                              height: 176,
                              child: CustomPaint(
                                painter: _ArEmblemPainter(
                                  drawProgress: drawProgress,
                                  ringProgress: ringProgress,
                                  orbitAngle: t * pi * 1.4,
                                  xColor: p.xColor,
                                  xStrong: p.xStrong,
                                  oColor: p.oColor,
                                  accentColor: p.accentViolet,
                                  surfaceColor: p.surfaceCardStrong,
                                  borderColor: p.borderStrong,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Opacity(
                              opacity: textProgress,
                              child: Transform.translate(
                                offset: Offset(0, (1 - textProgress) * 14),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'OX ',
                                          style: context.displayText(
                                            size: 28,
                                            letterSpacing: 1.5,
                                          ),
                                        ),
                                        ShaderMask(
                                          shaderCallback: (bounds) =>
                                              LinearGradient(
                                            colors: [
                                              p.xColor,
                                              p.accentIndigo,
                                              p.oColor,
                                            ],
                                          ).createShader(bounds),
                                          child: Text(
                                            'ARENA',
                                            style: context.displayText(
                                              size: 28,
                                              color: Colors.white,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.surfaceSubtle,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border:
                                            Border.all(color: p.borderSubtle),
                                      ),
                                      child: Text(
                                        'CRAFTED BY AR · MINIMAX AI',
                                        style: context.displayText(
                                          size: 10.5,
                                          color: p.textMuted,
                                          letterSpacing: 1.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ArEmblemPainter extends CustomPainter {
  const _ArEmblemPainter({
    required this.drawProgress,
    required this.ringProgress,
    required this.orbitAngle,
    required this.xColor,
    required this.xStrong,
    required this.oColor,
    required this.accentColor,
    required this.surfaceColor,
    required this.borderColor,
  });

  final double drawProgress;
  final double ringProgress;
  final double orbitAngle;
  final Color xColor;
  final Color xStrong;
  final Color oColor;
  final Color accentColor;
  final Color surfaceColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.44;

    // Outer rotating dashed/gradient ring
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(ringProgress.clamp(0.1, 1.2));
    canvas.rotate(orbitAngle);

    final ringRect = Rect.fromCircle(center: Offset.zero, radius: outerRadius);
    final ringPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          xColor,
          accentColor,
          oColor,
          xColor.withOpacity(0.15),
          xColor,
        ],
      ).createShader(ringRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(ringRect, 0, pi * 1.55, false, ringPaint);

    // Orbiting glowing dot
    final dotOffset = Offset(
      cos(pi * 1.55) * outerRadius,
      sin(pi * 1.55) * outerRadius,
    );
    canvas.drawCircle(
      dotOffset,
      6,
      Paint()
        ..color = oColor.withOpacity(0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(dotOffset, 3.6, Paint()..color = oColor);
    canvas.restore();

    // Inner glass hexagon/circle badge
    final badgeScale = ringProgress.clamp(0.0, 1.0);
    final innerRadius = size.width * 0.36 * badgeScale;
    canvas.drawCircle(
      center,
      innerRadius,
      Paint()..color = surfaceColor,
    );
    canvas.drawCircle(
      center,
      innerRadius,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Draw custom stylized "AR" monogram paths
    final w = size.width;
    final h = size.height;

    final aPath = Path()
      ..moveTo(w * 0.25, h * 0.63)
      ..lineTo(w * 0.365, h * 0.36)
      ..lineTo(w * 0.48, h * 0.63)
      ..moveTo(w * 0.295, h * 0.54)
      ..lineTo(w * 0.435, h * 0.54);

    final rPath = Path()
      ..moveTo(w * 0.55, h * 0.63)
      ..lineTo(w * 0.55, h * 0.36)
      ..lineTo(w * 0.665, h * 0.36)
      ..cubicTo(
        w * 0.745,
        h * 0.36,
        w * 0.745,
        h * 0.50,
        w * 0.665,
        h * 0.50,
      )
      ..lineTo(w * 0.55, h * 0.50)
      ..moveTo(w * 0.64, h * 0.50)
      ..lineTo(w * 0.74, h * 0.63);

    final monogramRect = Offset.zero & size;
    final monoShader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [xColor, accentColor, oColor],
    ).createShader(monogramRect);

    final glowPaint = Paint()
      ..shader = monoShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final strokePaint = Paint()
      ..shader = monoShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _drawAnimatedPath(canvas, aPath, drawProgress, glowPaint, strokePaint);
    final rProgress = ((drawProgress - 0.16) / 0.84).clamp(0.0, 1.0);
    _drawAnimatedPath(canvas, rPath, rProgress, glowPaint, strokePaint);
  }

  void _drawAnimatedPath(
    Canvas canvas,
    Path path,
    double progress,
    Paint glowPaint,
    Paint strokePaint,
  ) {
    if (progress <= 0) return;
    for (final metric in path.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, glowPaint);
      canvas.drawPath(extract, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArEmblemPainter oldDelegate) =>
      oldDelegate.drawProgress != drawProgress ||
      oldDelegate.ringProgress != ringProgress ||
      oldDelegate.orbitAngle != orbitAngle;
}
