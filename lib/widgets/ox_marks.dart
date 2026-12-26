import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/arena_theme.dart';

class OxMarkWidget extends StatefulWidget {
  const OxMarkWidget({
    super.key,
    required this.mark,
    this.size = 48,
    this.strokeWidth = 8,
    this.animated = false,
    this.glow = false,
    this.opacity = 1.0,
  });

  final PlayerMark mark;
  final double size;
  final double strokeWidth;
  final bool animated;
  final bool glow;
  final double opacity;

  @override
  State<OxMarkWidget> createState() => _OxMarkWidgetState();
}

class _OxMarkWidgetState extends State<OxMarkWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: widget.animated ? 0.0 : 1.0,
    );
    if (widget.animated) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant OxMarkWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mark != widget.mark) {
      if (widget.animated) {
        _controller.forward(from: 0);
      } else {
        _controller.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Opacity(
      opacity: widget.opacity,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeOutCubic.transform(_controller.value);
            return CustomPaint(
              painter: _OxMarkPainter(
                mark: widget.mark,
                progress: t,
                strokeWidth: widget.strokeWidth,
                startColor: widget.mark == PlayerMark.x ? p.xColor : p.oColor,
                endColor: widget.mark == PlayerMark.x ? p.xStrong : p.oStrong,
                glow: widget.glow,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OxMarkPainter extends CustomPainter {
  const _OxMarkPainter({
    required this.mark,
    required this.progress,
    required this.strokeWidth,
    required this.startColor,
    required this.endColor,
    required this.glow,
  });

  final PlayerMark mark;
  final double progress;
  final double strokeWidth;
  final Color startColor;
  final Color endColor;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [startColor, endColor],
    ).createShader(rect);

    if (glow) {
      final glowPaint = Paint()
        ..color = startColor.withOpacity(0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 1.45
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      _drawShape(canvas, size, glowPaint, progress);
    }

    final paint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    _drawShape(canvas, size, paint, progress);
  }

  void _drawShape(Canvas canvas, Size size, Paint paint, double t) {
    final pad = size.width * 0.22;
    if (mark == PlayerMark.x) {
      final p1 = (t / 0.65).clamp(0.0, 1.0);
      final p2 = ((t - 0.25) / 0.75).clamp(0.0, 1.0);
      if (p1 > 0) {
        final start = Offset(pad, pad);
        final end = Offset(
          pad + (size.width - 2 * pad) * p1,
          pad + (size.height - 2 * pad) * p1,
        );
        canvas.drawLine(start, end, paint);
      }
      if (p2 > 0) {
        final start = Offset(size.width - pad, pad);
        final end = Offset(
          size.width - pad - (size.width - 2 * pad) * p2,
          pad + (size.height - 2 * pad) * p2,
        );
        canvas.drawLine(start, end, paint);
      }
    } else {
      final radius = (size.width - 2 * pad) / 2;
      final center = Offset(size.width / 2, size.height / 2);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * t,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OxMarkPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.mark != mark ||
      oldDelegate.glow != glow ||
      oldDelegate.startColor != startColor;
}

class BrandLogoMark extends StatelessWidget {
  const BrandLogoMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.xSoft, p.oSoft],
        ),
        border: Border.all(color: p.borderStrong),
        boxShadow: [
          BoxShadow(
            color: p.xGlow.withOpacity(0.5),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _BrandLogoPainter(xColor: p.xColor, oColor: p.oColor),
      ),
    );
  }
}

class _BrandLogoPainter extends CustomPainter {
  const _BrandLogoPainter({required this.xColor, required this.oColor});

  final Color xColor;
  final Color oColor;

  @override
  void paint(Canvas canvas, Size size) {
    final sw = size.width * 0.095;
    final xPaint = Paint()
      ..color = xColor
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final oPaint = Paint()
      ..color = oColor
      ..strokeWidth = sw
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.24, size.height * 0.24),
      Offset(size.width * 0.46, size.height * 0.46),
      xPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.46, size.height * 0.24),
      Offset(size.width * 0.24, size.height * 0.46),
      xPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.68, size.height * 0.66),
      size.width * 0.145,
      oPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandLogoPainter oldDelegate) =>
      oldDelegate.xColor != xColor || oldDelegate.oColor != oColor;
}
