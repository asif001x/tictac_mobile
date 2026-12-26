import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/arena_theme.dart';
import 'glass_panel.dart';

class ResultModal extends StatelessWidget {
  const ResultModal({
    super.key,
    required this.evaluation,
    required this.playerXName,
    required this.playerOName,
    required this.mode,
    required this.difficulty,
    required this.moveCount,
    required this.durationMs,
    required this.scores,
    required this.onPlayAgain,
    required this.onClose,
  });

  final GameEvaluation evaluation;
  final String playerXName;
  final String playerOName;
  final GameMode mode;
  final Difficulty difficulty;
  final int moveCount;
  final int durationMs;
  final ScoreState scores;
  final VoidCallback onPlayAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDraw = evaluation.isDraw;
    final winner = evaluation.winner;
    final aiWon = mode == GameMode.pvc && winner == PlayerMark.o;

    final Color accent;
    final Color soft;
    final IconData icon;
    final String kicker;
    final String title;
    final String subtitle;

    if (isDraw) {
      accent = p.drawColor;
      soft = p.drawSoft;
      icon = Icons.handshake_rounded;
      kicker = 'ROUND COMPLETE';
      title = "It's a Draw!";
      subtitle = mode == GameMode.pvc && difficulty == Difficulty.hard
          ? 'Holding unbeatable Minimax to a draw is a true achievement.'
          : 'Razor-sharp defense on both sides. Ready for a tiebreaker?';
    } else if (aiWon) {
      accent = p.oColor;
      soft = p.oSoft;
      icon = Icons.smart_toy_rounded;
      kicker = 'AI VICTORY';
      title = '$playerOName Wins';
      subtitle = 'Shake it off — switch strategy or ask the chatbot for a hint!';
    } else {
      final isX = winner == PlayerMark.x;
      accent = isX ? p.xColor : p.oColor;
      soft = isX ? p.xSoft : p.oSoft;
      icon = Icons.emoji_events_rounded;
      kicker = 'VICTORY';
      title = '${isX ? playerXName : playerOName} Wins!';
      subtitle = mode == GameMode.pvc
          ? 'You cracked the AI grid! Think you can start a streak?'
          : 'Clean three-in-a-row! Time for a rematch?';
    }

    return ColoredBox(
      color: p.isDark ? const Color(0xAD03060F) : const Color(0x57142033),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.92, end: 1.0),
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: child,
              ),
              child: GlassPanel(
                borderRadius: 24,
                strong: true,
                borderColor: accent.withOpacity(0.45),
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          kicker,
                          style: context.displayText(
                            size: 11,
                            color: accent,
                            letterSpacing: 1.4,
                          ),
                        ),
                        IconButton(
                          onPressed: onClose,
                          visualDensity: VisualDensity.compact,
                          icon: Icon(Icons.close_rounded,
                              size: 20, color: p.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: soft,
                        border: Border.all(
                            color: accent.withOpacity(0.45), width: 2),
                      ),
                      child: Icon(icon, size: 34, color: accent),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: context.displayText(size: 24),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: context.bodyText(
                        size: 13,
                        color: p.textMuted,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _StatBox(
                            label: 'Moves',
                            value: '$moveCount / 9',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatBox(
                            label: 'Time',
                            value: formatDurationMs(durationMs),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatBox(
                            label: 'Score',
                            value: '${scores.xWins}-${scores.draws}-${scores.oWins}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton(
                              onPressed: onClose,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: p.borderStrong),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                              child: Text(
                                'Inspect Board',
                                style: context.bodyText(
                                  size: 13,
                                  color: p.textSecondary,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: FilledButton.icon(
                              onPressed: onPlayAgain,
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                              icon: const Icon(Icons.replay_rounded, size: 18),
                              label: Text(
                                'Play Again',
                                style: context.displayText(
                                  size: 13.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: context.bodyText(size: 10.5, color: p.textMuted),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: context.displayText(size: 14),
          ),
        ],
      ),
    );
  }
}
