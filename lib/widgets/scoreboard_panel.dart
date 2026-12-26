import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/arena_theme.dart';
import 'glass_panel.dart';

class ScoreboardPanel extends StatelessWidget {
  const ScoreboardPanel({
    super.key,
    required this.scores,
    required this.playerXName,
    required this.playerOName,
    required this.confirmReset,
    required this.onResetScores,
  });

  final ScoreState scores;
  final String playerXName;
  final String playerOName;
  final bool confirmReset;
  final VoidCallback onResetScores;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final total = scores.totalGames;
    final xPct = total == 0 ? 0.0 : scores.xWins / total;
    final drawPct = total == 0 ? 0.0 : scores.draws / total;
    final oPct = total == 0 ? 0.0 : scores.oWins / total;

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: p.drawSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(Icons.emoji_events_rounded,
                    size: 16, color: p.drawColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Scoreboard', style: context.displayText(size: 15)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.surfaceSubtle,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.borderSubtle),
                ),
                child: Text(
                  '$total ${total == 1 ? 'game' : 'games'}',
                  style: context.bodyText(
                    size: 11,
                    color: p.textMuted,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ScoreTile(
                  label: playerXName,
                  badge: 'X',
                  value: scores.xWins,
                  color: p.xColor,
                  soft: p.xSoft,
                  border: p.xBorder,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ScoreTile(
                  label: 'Draws',
                  badge: '=',
                  value: scores.draws,
                  color: p.drawColor,
                  soft: p.drawSoft,
                  border: p.drawBorder,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ScoreTile(
                  label: playerOName,
                  badge: 'O',
                  value: scores.oWins,
                  color: p.oColor,
                  soft: p.oSoft,
                  border: p.oBorder,
                ),
              ),
            ],
          ),
          if (total > 0) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Outcome Distribution',
                  style: context.bodyText(size: 11, color: p.textMuted),
                ),
                Text(
                  '${(xPct * 100).round()}% · ${(drawPct * 100).round()}% · ${(oPct * 100).round()}%',
                  style: context.bodyText(
                    size: 10.5,
                    color: p.textFaint,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    if (scores.xWins > 0)
                      Expanded(
                        flex: scores.xWins,
                        child: Container(color: p.xStrong),
                      ),
                    if (scores.draws > 0)
                      Expanded(
                        flex: scores.draws,
                        child: Container(color: p.drawColor),
                      ),
                    if (scores.oWins > 0)
                      Expanded(
                        flex: scores.oWins,
                        child: Container(color: p.oStrong),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (scores.streakWinner != null && scores.streakCount >= 2) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: scores.streakWinner == PlayerMark.x ? p.xSoft : p.oSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: scores.streakWinner == PlayerMark.x
                      ? p.xBorder
                      : p.oBorder,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: scores.streakWinner == PlayerMark.x
                            ? p.xColor
                            : p.oColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${scores.streakWinner == PlayerMark.x ? playerXName : playerOName} Streak',
                        style: context.bodyText(
                          size: 12,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${scores.streakCount} wins',
                    style: context.displayText(
                      size: 13,
                      color: scores.streakWinner == PlayerMark.x
                          ? p.xColor
                          : p.oColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (total > 0) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: OutlinedButton.icon(
                onPressed: onResetScores,
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.dangerColor,
                  backgroundColor: confirmReset ? p.dangerSoft : Colors.transparent,
                  side: BorderSide(
                    color: confirmReset ? p.dangerColor : p.dangerBorder,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                label: Text(
                  confirmReset ? 'Tap again to confirm' : 'Reset Score',
                  style: context.bodyText(
                    size: 12,
                    color: p.dangerColor,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.label,
    required this.badge,
    required this.value,
    required this.color,
    required this.soft,
    required this.border,
  });

  final String label;
  final String badge;
  final int value;
  final Color color;
  final Color soft;
  final Color border;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: border.withOpacity(0.65)),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.bodyText(
              size: 10.5,
              color: p.textSecondary,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: context.displayText(size: 22, color: color, height: 1.05),
          ),
          const SizedBox(height: 2),
          Text(
            badge,
            style: context.bodyText(
              size: 10,
              color: color.withOpacity(0.85),
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
