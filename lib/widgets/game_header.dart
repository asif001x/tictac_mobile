import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/arena_theme.dart';
import 'glass_panel.dart';

class GameHeader extends StatelessWidget {
  const GameHeader({
    super.key,
    required this.playerXName,
    required this.playerOName,
    required this.mode,
    required this.difficultyLabel,
    required this.currentPlayer,
    required this.evaluation,
    required this.isThinking,
    required this.scores,
    required this.roundNumber,
    required this.moveCount,
  });

  final String playerXName;
  final String playerOName;
  final GameMode mode;
  final String difficultyLabel;
  final PlayerMark currentPlayer;
  final GameEvaluation evaluation;
  final bool isThinking;
  final ScoreState scores;
  final int roundNumber;
  final int moveCount;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final xActive = !evaluation.isTerminal && currentPlayer == PlayerMark.x;
    final oActive = !evaluation.isTerminal && currentPlayer == PlayerMark.o;

    final String bannerText;
    final Color bannerColor;
    final Color bannerSoft;
    if (evaluation.isDraw) {
      bannerText = "It's a Draw! Evenly matched.";
      bannerColor = p.drawColor;
      bannerSoft = p.drawSoft;
    } else if (evaluation.winner == PlayerMark.x) {
      bannerText = '$playerXName wins Round $roundNumber!';
      bannerColor = p.xColor;
      bannerSoft = p.xSoft;
    } else if (evaluation.winner == PlayerMark.o) {
      bannerText = '$playerOName wins Round $roundNumber!';
      bannerColor = p.oColor;
      bannerSoft = p.oSoft;
    } else if (isThinking) {
      bannerText = '$playerOName is thinking';
      bannerColor = p.oColor;
      bannerSoft = p.oSoft;
    } else {
      final activeName = currentPlayer == PlayerMark.x ? playerXName : playerOName;
      bannerText = "$activeName's turn (${currentPlayer.code})";
      bannerColor = currentPlayer == PlayerMark.x ? p.xColor : p.oColor;
      bannerSoft = currentPlayer == PlayerMark.x ? p.xSoft : p.oSoft;
    }

    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _PlayerCard(
                  mark: PlayerMark.x,
                  name: playerXName,
                  role: mode == GameMode.pvc ? 'You' : 'Player 1',
                  score: scores.xWins,
                  active: xActive,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.surfaceSubtle,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.borderSubtle),
                  ),
                  child: Text(
                    'VS',
                    style: context.displayText(
                      size: 10.5,
                      color: p.textFaint,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _PlayerCard(
                  mark: PlayerMark.o,
                  name: playerOName,
                  role: mode == GameMode.pvc ? difficultyLabel : 'Player 2',
                  score: scores.oWins,
                  active: oActive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: bannerSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: bannerColor.withOpacity(0.35)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: bannerColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          bannerText,
                          overflow: TextOverflow.ellipsis,
                          style: context.bodyText(
                            size: 12.5,
                            color: bannerColor,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (isThinking) ...[
                        const SizedBox(width: 6),
                        ThinkingDots(color: bannerColor),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'R$roundNumber · $moveCount/9',
                  style: context.bodyText(
                    size: 11,
                    color: p.textMuted,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard({
    required this.mark,
    required this.name,
    required this.role,
    required this.score,
    required this.active,
  });

  final PlayerMark mark;
  final String name;
  final String role;
  final int score;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = mark == PlayerMark.x ? p.xColor : p.oColor;
    final soft = mark == PlayerMark.x ? p.xSoft : p.oSoft;
    final border = mark == PlayerMark.x ? p.xBorder : p.oBorder;
    final glow = mark == PlayerMark.x ? p.xGlow : p.oGlow;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: active ? soft : p.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active ? border : p.borderSubtle,
          width: active ? 1.6 : 1,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: glow.withOpacity(0.32),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                mark.code,
                style: context.displayText(size: 17, color: color),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.displayText(size: 12.5),
                ),
                Text(
                  role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.bodyText(size: 10.5, color: p.textMuted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: p.bgElevated.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Text(
              '$score',
              style: context.displayText(size: 12.5, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class ThinkingDots extends StatefulWidget {
  const ThinkingDots({super.key, required this.color});

  final Color color;

  @override
  State<ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<ThinkingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (_controller.value + i * 0.22) % 1.0;
            final active = phase < 0.45;
            return Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withOpacity(active ? 1.0 : 0.3),
              ),
            );
          }),
        );
      },
    );
  }
}
