import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../models/game_models.dart';

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.ratio,
    required this.color,
    required this.rotation,
    required this.spin,
    required this.tilt,
    required this.tiltSpeed,
  });

  double x;
  double y;
  double vx;
  double vy;
  final double size;
  final double ratio;
  final Color color;
  double rotation;
  final double spin;
  double tilt;
  final double tiltSpeed;
  double alpha = 1.0;
}

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    super.key,
    required this.burstKey,
    required this.winner,
    required this.enabled,
  });

  final int burstKey;
  final PlayerMark? winner;
  final bool enabled;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final Random _random = Random();
  final List<_Particle> _particles = [];
  Size _lastSize = Size.zero;

  static const _xColors = [
    Color(0xFF22D3EE),
    Color(0xFF38BDF8),
    Color(0xFF818CF8),
    Color(0xFFE0F2FE),
    Color(0xFF34D399),
  ];

  static const _oColors = [
    Color(0xFFFB7185),
    Color(0xFFF43F5E),
    Color(0xFFFBBF24),
    Color(0xFFFFE4E6),
    Color(0xFFA78BFA),
  ];

  static const _defaultColors = [
    Color(0xFF22D3EE),
    Color(0xFFFB7185),
    Color(0xFF818CF8),
    Color(0xFFFBBF24),
    Color(0xFF34D399),
  ];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.burstKey != oldWidget.burstKey &&
        widget.burstKey > 0 &&
        widget.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _launch());
    }
  }

  void _launch() {
    if (!mounted || _lastSize == Size.zero) return;
    _particles.clear();
    final palette = widget.winner == PlayerMark.x
        ? _xColors
        : (widget.winner == PlayerMark.o ? _oColors : _defaultColors);

    for (var i = 0; i < 100; i++) {
      final fromLeft = i % 2 == 0;
      final originX = fromLeft ? _lastSize.width * 0.14 : _lastSize.width * 0.86;
      final originY = _lastSize.height * 0.42;
      final angle = (fromLeft ? -pi * 0.3 : -pi * 0.7) +
          (_random.nextDouble() - 0.5) * 0.9;
      final speed = 7 + _random.nextDouble() * 11;
      _particles.add(
        _Particle(
          x: originX + (_random.nextDouble() - 0.5) * 32,
          y: originY + (_random.nextDouble() - 0.5) * 28,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed - _random.nextDouble() * 2.5,
          size: 6 + _random.nextDouble() * 6,
          ratio: 0.45 + _random.nextDouble() * 0.7,
          color: palette[_random.nextInt(palette.length)],
          rotation: _random.nextDouble() * pi * 2,
          spin: (_random.nextDouble() - 0.5) * 0.28,
          tilt: _random.nextDouble() * pi * 2,
          tiltSpeed: 0.08 + _random.nextDouble() * 0.14,
        ),
      );
    }

    if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final ms = elapsed.inMilliseconds;
    var alive = 0;
    for (final p in _particles) {
      p.vy += 0.26;
      p.vx *= 0.986;
      p.vy *= 0.992;
      p.x += p.vx;
      p.y += p.vy;
      p.rotation += p.spin;
      p.tilt += p.tiltSpeed;
      if (ms > 1900) {
        p.alpha = (1.0 - (ms - 1900) / 1400.0).clamp(0.0, 1.0);
      }
      if (p.alpha > 0.01 && p.y < _lastSize.height + 40) {
        alive++;
      }
    }
    if (alive == 0 || ms > 3400) {
      _particles.clear();
      _ticker.stop();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _lastSize = Size(constraints.maxWidth, constraints.maxHeight);
        if (_particles.isEmpty) return const SizedBox.shrink();
        return IgnorePointer(
          child: CustomPaint(
            size: _lastSize,
            painter: _ConfettiPainter(particles: _particles),
          ),
        );
      },
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.particles});

  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      if (p.alpha <= 0.01) continue;
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      canvas.scale(cos(p.tilt), 1.0);
      paint.color = p.color.withOpacity(p.alpha);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * p.ratio,
          ),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
