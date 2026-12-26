import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/arena_theme.dart';
import 'glass_panel.dart';

class ModeSelectorPanel extends StatelessWidget {
  const ModeSelectorPanel({
    super.key,
    required this.mode,
    required this.onSelectMode,
  });

  final GameMode mode;
  final ValueChanged<GameMode> onSelectMode;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
                  color: p.xSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(Icons.sports_esports_rounded,
                    size: 16, color: p.xColor),
              ),
              const SizedBox(width: 10),
              Text(
                'Game Mode',
                style: context.displayText(size: 15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ModeButton(
                  selected: mode == GameMode.pvc,
                  icon: Icons.smart_toy_rounded,
                  label: 'vs AI',
                  sub: 'Solo challenge',
                  accentColor: p.xColor,
                  softColor: p.xSoft,
                  borderColor: p.xBorder,
                  onTap: () => onSelectMode(GameMode.pvc),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ModeButton(
                  selected: mode == GameMode.pvp,
                  icon: Icons.people_alt_rounded,
                  label: 'vs Player',
                  sub: 'Local 2P duel',
                  accentColor: p.oColor,
                  softColor: p.oSoft,
                  borderColor: p.oBorder,
                  onTap: () => onSelectMode(GameMode.pvp),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.sub,
    required this.accentColor,
    required this.softColor,
    required this.borderColor,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final String sub;
  final Color accentColor;
  final Color softColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? softColor : p.surfaceSubtle,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? borderColor : p.borderSubtle,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon,
                      size: 18, color: selected ? accentColor : p.textMuted),
                  if (selected)
                    Icon(Icons.check_circle_rounded,
                        size: 15, color: accentColor),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: context.displayText(
                  size: 13.5,
                  color: selected ? p.textPrimary : p.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style: context.bodyText(size: 11, color: p.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DifficultySelectorPanel extends StatelessWidget {
  const DifficultySelectorPanel({
    super.key,
    required this.difficulty,
    required this.mode,
    required this.onSelectDifficulty,
  });

  final Difficulty difficulty;
  final GameMode mode;
  final ValueChanged<Difficulty> onSelectDifficulty;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final disabled = mode != GameMode.pvc;
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Opacity(
        opacity: disabled ? 0.55 : 1.0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: p.oSoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(Icons.bolt_rounded, size: 17, color: p.oColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AI Difficulty',
                    style: context.displayText(size: 15),
                  ),
                ),
                if (disabled)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.surfaceSubtle,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'PvP Mode',
                      style: context.bodyText(size: 10.5, color: p.textMuted),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ...Difficulty.values.map((d) {
              final info = ArenaConstants.difficulties[d]!;
              final active = difficulty == d;
              final icon = switch (d) {
                Difficulty.easy => Icons.spa_rounded,
                Difficulty.medium => Icons.psychology_alt_rounded,
                Difficulty.hard => Icons.local_fire_department_rounded,
              };
              final color = switch (d) {
                Difficulty.easy => p.successColor,
                Difficulty.medium => p.drawColor,
                Difficulty.hard => p.oColor,
              };
              final soft = switch (d) {
                Difficulty.easy => p.successSoft,
                Difficulty.medium => p.drawSoft,
                Difficulty.hard => p.oSoft,
              };
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: disabled ? null : () => onSelectDifficulty(d),
                    borderRadius: BorderRadius.circular(13),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: active ? soft : p.surfaceSubtle,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: active ? color.withOpacity(0.45) : p.borderSubtle,
                          width: active ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(icon, size: 17, color: color),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      info.label,
                                      style: context.displayText(size: 13.5),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        info.tagline,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.bodyText(
                                          size: 10.5,
                                          color: color,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  info.description,
                                  style: context.bodyText(
                                    size: 11,
                                    color: p.textMuted,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (active)
                            Icon(Icons.check_circle_rounded,
                                size: 16, color: color),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
