import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/arena_theme.dart';

class AmbientBackdrop extends StatefulWidget {
  const AmbientBackdrop({
    super.key,
    required this.animationsEnabled,
    required this.child,
  });

  final bool animationsEnabled;
  final Widget child;

  @override
  State<AmbientBackdrop> createState() => _AmbientBackdropState();
}

class _AmbientBackdropState extends State<AmbientBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    if (widget.animationsEnabled) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AmbientBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animationsEnabled != oldWidget.animationsEnabled) {
      if (widget.animationsEnabled) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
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
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: p.bgBase,
            gradient: RadialGradient(
              center: const Alignment(0, -1.1),
              radius: 1.25,
              colors: [p.orbAccent.withOpacity(0.55), p.bgBase],
              stops: const [0.0, 0.72],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = widget.animationsEnabled ? _controller.value : 0.35;
            final dx = sin(t * pi) * 32;
            final dy = cos(t * pi) * 26;
            return Stack(
              children: [
                Positioned(
                  top: -120 + dy,
                  left: -100 + dx,
                  child: _GlowOrb(color: p.orbX, size: 380),
                ),
                Positioned(
                  bottom: -140 - dy,
                  right: -100 - dx,
                  child: _GlowOrb(color: p.orbO, size: 410),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DotGridPainter(dotColor: p.gridDot),
                  ),
                ),
              ],
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 72, sigmaY: 72),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({required this.dotColor});

  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor;
    const spacing = 26.0;
    final center = Offset(size.width / 2, size.height * 0.42);
    final maxDist = max(size.width, size.height) * 0.58;

    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        final dist = (Offset(x, y) - center).distance;
        final fade = (1.0 - (dist / maxDist)).clamp(0.0, 1.0);
        if (fade <= 0.04) continue;
        paint.color = dotColor.withOpacity(dotColor.opacity * fade);
        canvas.drawCircle(Offset(x, y), 1.15, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor;
}
