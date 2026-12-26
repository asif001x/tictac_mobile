import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/arena_theme.dart';
import 'glass_panel.dart';

class MatchHistoryPanel extends StatefulWidget {
  const MatchHistoryPanel({
    super.key,
    required this.history,
    required this.confirmClear,
    required this.onClearHistory,
    this.maxHeight,
  });

  final List<MatchRecord> history;
  final bool confirmClear;
  final VoidCallback onClearHistory;
  final double? maxHeight;

  @override
  State<MatchHistoryPanel> createState() => _MatchHistoryPanelState();
}

class _MatchHistoryPanelState extends State<MatchHistoryPanel> {
  HistoryFilter _filter = HistoryFilter.all;

  List<MatchRecord> get _filtered {
    return widget.history.where((m) {
      return switch (_filter) {
        HistoryFilter.all => true,
        HistoryFilter.x => m.winner == PlayerMark.x,
        HistoryFilter.o => m.winner == PlayerMark.o,
        HistoryFilter.draw => m.isDraw,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = _filtered;

    final listContent = items.isEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history_rounded, size: 34, color: p.textFaint),
                const SizedBox(height: 8),
                Text(
                  widget.history.isEmpty ? 'No matches yet' : 'No matching games',
                  style: context.displayText(size: 13.5, color: p.textSecondary),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.history.isEmpty
                      ? 'Finished rounds will appear here with board previews.'
                      : 'Try switching the filter chip above.',
                  textAlign: TextAlign.center,
                  style: context.bodyText(size: 11.5, color: p.textMuted),
                ),
              ],
            ),
          )
        : ListView.separated(
            shrinkWrap: widget.maxHeight == null,
            physics: widget.maxHeight == null
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, idx) => _HistoryRow(record: items[idx]),
          );

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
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
                child: Icon(Icons.history_rounded, size: 16, color: p.xColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Match History',
                  style: context.displayText(size: 15),
                ),
              ),
              if (widget.history.isNotEmpty)
                InkWell(
                  onTap: widget.onClearHistory,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Text(
                      widget.confirmClear ? 'Confirm?' : 'Clear',
                      style: context.bodyText(
                        size: 11.5,
                        color: p.dangerColor,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _FilterChip(
                label: 'All',
                count: widget.history.length,
                active: _filter == HistoryFilter.all,
                onTap: () => setState(() => _filter = HistoryFilter.all),
              ),
              _FilterChip(
                label: 'X Wins',
                count:
                    widget.history.where((e) => e.winner == PlayerMark.x).length,
                active: _filter == HistoryFilter.x,
                accentColor: p.xColor,
                onTap: () => setState(() => _filter = HistoryFilter.x),
              ),
              _FilterChip(
                label: 'O Wins',
                count:
                    widget.history.where((e) => e.winner == PlayerMark.o).length,
                active: _filter == HistoryFilter.o,
                accentColor: p.oColor,
                onTap: () => setState(() => _filter = HistoryFilter.o),
              ),
              _FilterChip(
                label: 'Draws',
                count: widget.history.where((e) => e.isDraw).length,
                active: _filter == HistoryFilter.draw,
                accentColor: p.drawColor,
                onTap: () => setState(() => _filter = HistoryFilter.draw),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (widget.maxHeight != null)
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: widget.maxHeight!),
              child: listContent,
            )
          else
            listContent,
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
    this.accentColor,
  });

  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = accentColor ?? p.textPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? color.withOpacity(0.14) : p.surfaceSubtle,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? color.withOpacity(0.45) : p.borderSubtle,
          ),
        ),
        child: Text(
          '$label ($count)',
          style: context.bodyText(
            size: 11,
            color: active ? color : p.textMuted,
            weight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.record});

  final MatchRecord record;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color outcomeColor;
    final Color outcomeSoft;
    final String outcomeLabel;
    if (record.isDraw) {
      outcomeColor = p.drawColor;
      outcomeSoft = p.drawSoft;
      outcomeLabel = 'Draw';
    } else if (record.winner == PlayerMark.x) {
      outcomeColor = p.xColor;
      outcomeSoft = p.xSoft;
      outcomeLabel = '${record.playerXName} Won';
    } else {
      outcomeColor = p.oColor;
      outcomeSoft = p.oSoft;
      outcomeLabel = '${record.playerOName} Won';
    }

    final modeLabel = record.mode == GameMode.pvc
        ? 'AI · ${ArenaConstants.difficulties[record.difficulty]!.label}'
        : 'PvP';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Row(
        children: [
          _MiniBoard(board: record.board),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: outcomeSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          outcomeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.bodyText(
                            size: 11.5,
                            color: outcomeColor,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formatClockTime(record.timestamp),
                      style: context.bodyText(size: 10.5, color: p.textFaint),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                      modeLabel,
                      style: context.bodyText(
                        size: 11,
                        color: p.textSecondary,
                        weight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      ' · ${record.moveCount} moves · ${formatDurationMs(record.durationMs)}',
                      style: context.bodyText(size: 11, color: p.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBoard extends StatelessWidget {
  const _MiniBoard({required this.board});

  final List<PlayerMark?> board;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.bgElevated,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: p.borderSubtle),
      ),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 9,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemBuilder: (context, i) {
          final m = board[i];
          return Container(
            decoration: BoxDecoration(
              color: m == PlayerMark.x
                  ? p.xSoft
                  : (m == PlayerMark.o ? p.oSoft : p.surfaceSubtle),
              borderRadius: BorderRadius.circular(2.5),
            ),
            child: m == null
                ? null
                : Center(
                    child: Text(
                      m.code,
                      style: context.displayText(
                        size: 8.5,
                        color: m == PlayerMark.x ? p.xColor : p.oColor,
                        height: 1,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
