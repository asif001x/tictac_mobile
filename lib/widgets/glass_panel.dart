import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/arena_theme.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.strong = false,
    this.borderColor,
    this.blurSigma = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool strong;
  final Color? borderColor;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(borderRadius);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: p.isDark
                ? Colors.black.withOpacity(0.45)
                : const Color(0xFF1E3A5F).withOpacity(0.09),
            blurRadius: 32,
            offset: const Offset(0, 14),
            spreadRadius: -14,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: strong ? p.surfaceCardStrong : p.surfaceCard,
              borderRadius: radius,
              border: Border.all(
                color: borderColor ?? p.borderSubtle,
                width: 1,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  p.borderHighlight.withOpacity(p.isDark ? 0.05 : 0.35),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.45],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
