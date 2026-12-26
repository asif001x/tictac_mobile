import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/arena_theme.dart';
import 'glass_panel.dart';
import 'ox_marks.dart';

class GameBoard extends StatefulWidget {
  const GameBoard({
    super.key,
    required this.board,
    required this.currentPlayer,
    required this.evaluation,
    required this.isInputLocked,
    required this.hintedIndex,
    required this.animationsEnabled,
    required this.loseShakeKey,
    required this.onCellTap,
  });

  final List<PlayerMark?> board;
  final PlayerMark currentPlayer;
  final GameEvaluation evaluation;
  final bool isInputLocked;
  final int? hintedIndex;
  final bool animationsEnabled;
  final int loseShakeKey;
  final ValueChanged<int> onCellTap;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> with TickerProviderStateMixin {
  int? _hoveredIndex;
  late final AnimationController _winLineController;
  late final AnimationController _shakeController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _winLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant GameBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.evaluation.line != null && oldWidget.evaluation.line == null) {
      if (widget.animationsEnabled) {
        _winLineController.forward(from: 0);
      } else {
        _winLineController.value = 1;
      }
    } else if (widget.evaluation.line == null &&
        oldWidget.evaluation.line != null) {
      _winLineController.reset();
    }

    if (widget.loseShakeKey != oldWidget.loseShakeKey &&
        widget.loseShakeKey > 0 &&
        widget.animationsEnabled) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _winLineController.dispose();
    _shakeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final winLine = widget.evaluation.line;
    final isDraw = widget.evaluation.isDraw;

    return AnimatedBuilder(
      animation: Listenable.merge([_shakeController, _pulseController]),
      builder: (context, child) {
        final shakeT = _shakeController.value;
        final shakeOffset = widget.animationsEnabled && shakeT > 0 && shakeT < 1
            ? sin(shakeT * pi * 5) * (1 - shakeT) * 9
            : 0.0;
        final drawBorder = isDraw
            ? Color.lerp(p.drawBorder, p.drawColor, _pulseController.value)!
            : null;
        return Transform.translate(
          offset: Offset(shakeOffset, 0),
          child: GlassPanel(
            borderRadius: 26,
            padding: const EdgeInsets.all(14),
            borderColor: drawBorder ?? p.borderStrong,
            strong: true,
            child: child!,
          ),
        );
      },
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 11,
                mainAxisSpacing: 11,
              ),
              itemCount: 9,
              itemBuilder: (context, idx) {
                final mark = widget.board[idx];
                final isWinner = winLine?.contains(idx) ?? false;
                final isHinted = widget.hintedIndex == idx && mark == null;
                final isHovered = _hoveredIndex == idx &&
                    !widget.isInputLocked &&
                    mark == null;
                return _BoardCell(
                  mark: mark,
                  ghostMark: widget.currentPlayer,
                  isWinner: isWinner,
                  isHinted: isHinted,
                  isHovered: isHovered,
                  isLocked: widget.isInputLocked || mark != null,
                  animationsEnabled: widget.animationsEnabled,
                  pulseValue: _pulseController.value,
                  onEnter: () => setState(() => _hoveredIndex = idx),
                  onExit: () {
                    if (_hoveredIndex == idx) {
                      setState(() => _hoveredIndex = null);
                    }
                  },
                  onTap: () => widget.onCellTap(idx),
                );
              },
            ),
            if (winLine != null && winLine.length == 3)
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _winLineController,
                  builder: (context, _) {
                    final color = widget.evaluation.winner == PlayerMark.x
                        ? p.xStrong
                        : p.oStrong;
                    return CustomPaint(
                      painter: _WinLinePainter(
                        line: winLine,
                        progress: Curves.easeOutCubic
                            .transform(_winLineController.value),
                        color: color,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BoardCell extends StatelessWidget {
  const _BoardCell({
    required this.mark,
    required this.ghostMark,
    required this.isWinner,
    required this.isHinted,
    required this.isHovered,
    required this.isLocked,
    required this.animationsEnabled,
    required this.pulseValue,
    required this.onEnter,
    required this.onExit,
    required this.onTap,
  });

  final PlayerMark? mark;
  final PlayerMark ghostMark;
  final bool isWinner;
  final bool isHinted;
  final bool isHovered;
  final bool isLocked;
  final bool animationsEnabled;
  final double pulseValue;
  final VoidCallback onEnter;
  final VoidCallback onExit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final winnerColor = mark == PlayerMark.x ? p.xColor : p.oColor;
    final winnerSoft = mark == PlayerMark.x ? p.xSoft : p.oSoft;
    final winnerBorder = mark == PlayerMark.x ? p.xBorder : p.oBorder;
    final winnerGlow = mark == PlayerMark.x ? p.xGlow : p.oGlow;

    final bgColor = isWinner
        ? winnerSoft
        : (isHinted
            ? p.drawSoft
            : (isHovered ? p.surfaceCellHover : p.surfaceCell));

    final borderColor = isWinner
        ? winnerBorder
        : (isHinted
            ? Color.lerp(p.drawBorder, p.drawColor, pulseValue)!
            : (isHovered
                ? (ghostMark == PlayerMark.x ? p.xBorder : p.oBorder)
                : p.borderCell));

    final scale = isWinner && animationsEnabled
        ? 1.0 + 0.04 * pulseValue
        : (isHovered ? 1.015 : 1.0);

    return MouseRegion(
      cursor: isLocked ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => onEnter(),
      onExit: (_) => onExit(),
      child: GestureDetector(
        onTap: isLocked ? null : onTap,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(18),
              gradient: (!isWinner && !isHinted && !isHovered)
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        p.surfaceCell,
                        p.isDark
                            ? p.bgElevated.withOpacity(0.92)
                            : const Color(0xFFF3F7FE),
                      ],
                    )
                  : null,
              border: Border.all(
                color: borderColor,
                width: (isWinner || isHinted) ? 2.1 : 1.25,
              ),
              boxShadow: isWinner
                  ? [
                      BoxShadow(
                        color: winnerGlow.withOpacity(0.65),
                        blurRadius: 18,
                        spreadRadius: -2,
                      ),
                    ]
                  : (isHinted
                      ? [
                          BoxShadow(
                            color: p.drawColor.withOpacity(0.35 + 0.2 * pulseValue),
                            blurRadius: 18,
                            spreadRadius: -2,
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: p.isDark
                                ? Colors.black.withOpacity(0.34)
                                : const Color(0xFF1E3A5F).withOpacity(0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: p.borderHighlight.withOpacity(p.isDark ? 0.04 : 0.7),
                            blurRadius: 0,
                            offset: const Offset(0, -1),
                          ),
                        ]),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final markSize = constraints.maxWidth * 0.68;
                final sw = max(6.5, markSize * 0.145);
                if (mark != null) {
                  return Center(
                    child: OxMarkWidget(
                      mark: mark!,
                      size: markSize,
                      strokeWidth: sw,
                      animated: animationsEnabled,
                      glow: isWinner,
                    ),
                  );
                }
                if (isHovered) {
                  return Center(
                    child: OxMarkWidget(
                      mark: ghostMark,
                      size: markSize * 0.92,
                      strokeWidth: sw * 0.9,
                      animated: false,
                      opacity: 0.22,
                    ),
                  );
                }
                if (isHinted) {
                  return Center(
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: p.drawColor,
                      size: markSize * 0.44,
                    ),
                  );
                }
                if (isWinner) {
                  return Center(
                    child: Icon(Icons.star, color: winnerColor),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _WinLinePainter extends CustomPainter {
  const _WinLinePainter({
    required this.line,
    required this.progress,
    required this.color,
  });

  final List<int> line;
  final double progress;
  final Color color;

  Offset _cellCenter(int idx, Size size) {
    final col = idx % 3;
    final row = idx ~/ 3;
    const gap = 11.0;
    final cellW = (size.width - gap * 2) / 3;
    final cellH = (size.height - gap * 2) / 3;
    return Offset(
      col * (cellW + gap) + cellW / 2,
      row * (cellH + gap) + cellH / 2,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = _cellCenter(line.first, size);
    final p2 = _cellCenter(line.last, size);
    final delta = p2 - p1;
    final len = delta.distance == 0 ? 1.0 : delta.distance;
    final unit = delta / len;
    final start = p1 - unit * 16;
    final fullEnd = p2 + unit * 16;
    final end = Offset.lerp(start, fullEnd, progress)!;

    final glow = Paint()
      ..color = color.withOpacity(0.55)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    canvas.drawLine(start, end, glow);

    final core = Paint()
      ..color = color
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, core);
  }

  @override
  bool shouldRepaint(covariant _WinLinePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.line != line;
}
