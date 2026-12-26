import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/game_models.dart';
import '../state/arena_controller.dart';
import '../theme/arena_theme.dart';
import '../widgets/ambient_backdrop.dart';
import '../widgets/ar_intro_overlay.dart';
import '../widgets/chatbot_panel.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/game_board.dart';
import '../widgets/game_header.dart';
import '../widgets/match_history_panel.dart';
import '../widgets/mode_difficulty_panels.dart';
import '../widgets/ox_marks.dart';
import '../widgets/result_dialog.dart';
import '../widgets/settings_drawer.dart';
import '../widgets/scoreboard_panel.dart';

class ArenaScreen extends StatefulWidget {
  const ArenaScreen({
    super.key,
    required this.controller,
    this.showIntro = true,
  });

  final ArenaController controller;
  final bool showIntro;

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FocusNode _keyboardFocus = FocusNode();
  int _mobileTab = 0; // 0: Arena, 1: Stats, 2: History
  late bool _showIntro = widget.showIntro;

  @override
  void dispose() {
    _keyboardFocus.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final primaryFocus = FocusManager.instance.primaryFocus;
    if (primaryFocus != null && primaryFocus != _keyboardFocus) {
      // Allow typing in text inputs (settings names / chatbot).
      final context = primaryFocus.context;
      if (context != null &&
          context.findAncestorWidgetOfExactType<EditableText>() != null) {
        return KeyEventResult.ignored;
      }
    }

    final key = event.logicalKey;
    final ctrl = widget.controller;
    if (key == LogicalKeyboardKey.keyR) {
      ctrl.restartCurrentRound();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyN) {
      ctrl.startNewGame();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyM) {
      ctrl.toggleSound();
      return KeyEventResult.handled;
    }

    final digitKeys = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit9,
    ];
    final idx = digitKeys.indexOf(key);
    if (idx >= 0) {
      ctrl.handleCellTap(idx);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final p = context.palette;
        final width = MediaQuery.sizeOf(context).width;
        final isDesktop = width >= 1080;
        final isTablet = width >= 720 && width < 1080;

        return Focus(
          focusNode: _keyboardFocus,
          autofocus: true,
          onKeyEvent: _handleKeyEvent,
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: p.bgBase,
            endDrawer: Drawer(
              width: width < 420 ? width * 0.9 : 360,
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: SettingsDrawerContent(controller: ctrl),
            ),
            body: AmbientBackdrop(
              animationsEnabled: ctrl.settings.animationsEnabled,
              child: Stack(
                children: [
                  Column(
                    children: [
                      _Navbar(
                        controller: ctrl,
                        isCompact: width < 600,
                        onOpenSettings: () =>
                            _scaffoldKey.currentState?.openEndDrawer(),
                      ),
                      Expanded(
                        child: isDesktop
                            ? _DesktopDashboard(controller: ctrl)
                            : (isTablet
                                ? _TabletDashboard(controller: ctrl)
                                : _MobileDashboard(
                                    controller: ctrl,
                                    activeTab: _mobileTab,
                                  )),
                      ),
                      if (width < 720)
                        _MobileTabBar(
                          activeTab: _mobileTab,
                          historyCount: ctrl.history.length,
                          onSelect: (idx) => setState(() => _mobileTab = idx),
                        ),
                      if (isDesktop) _DesktopFooter(),
                    ],
                  ),
                  Positioned.fill(
                    child: ConfettiOverlay(
                      burstKey: ctrl.confettiKey,
                      winner: ctrl.evaluation.winner,
                      enabled: ctrl.settings.confettiEnabled &&
                          ctrl.settings.animationsEnabled,
                    ),
                  ),
                  if (ctrl.showResultDialog && ctrl.evaluation.isTerminal)
                    Positioned.fill(
                      child: ResultModal(
                        evaluation: ctrl.evaluation,
                        playerXName: ctrl.playerXName,
                        playerOName: ctrl.playerOName,
                        mode: ctrl.settings.mode,
                        difficulty: ctrl.settings.difficulty,
                        moveCount: ctrl.moveCount,
                        durationMs: ctrl.lastDurationMs,
                        scores: ctrl.scores,
                        onPlayAgain: ctrl.startNewGame,
                        onClose: ctrl.closeResultDialog,
                      ),
                    ),
                  ChatbotDock(controller: ctrl),
                  if (_showIntro)
                    Positioned.fill(
                      child: ArIntroOverlay(
                        onFinished: () {
                          if (mounted) setState(() => _showIntro = false);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Navbar extends StatelessWidget {
  const _Navbar({
    required this.controller,
    required this.isCompact,
    required this.onOpenSettings,
  });

  final ArenaController controller;
  final bool isCompact;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ctrl = controller;
    final s = ctrl.settings;
    final statusText = s.mode == GameMode.pvc
        ? 'vs AI · ${ctrl.activeDifficulty.label}'
        : 'Local PvP';

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: p.bgBase.withOpacity(0.76),
            border: Border(
              bottom: BorderSide(color: p.borderSubtle),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 14 : 22,
                vertical: 10,
              ),
              child: Row(
                children: [
                  const BrandLogoMark(size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'OX ',
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: context.displayText(
                                  size: isCompact ? 15.5 : 17,
                                ),
                              ),
                            ),
                            Flexible(
                              child: ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [p.xColor, p.oColor],
                                ).createShader(bounds),
                                child: Text(
                                  'Arena',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.displayText(
                                    size: isCompact ? 15.5 : 17,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (!isCompact)
                          Text(
                            'Tic Tac Toe · Minimax AI & Bilingual Bot',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                context.bodyText(size: 11, color: p.textMuted),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (!isCompact && MediaQuery.sizeOf(context).width >= 860) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: p.surfaceSubtle,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.borderSubtle),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.successColor,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            statusText,
                            style: context.bodyText(
                              size: 11.5,
                              color: p.textSecondary,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  _NavIconBtn(
                    tooltip: s.isDarkMode ? 'Light mode' : 'Dark mode',
                    icon: s.isDarkMode
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    compact: isCompact,
                    onPressed: ctrl.toggleTheme,
                  ),
                  SizedBox(width: isCompact ? 4 : 6),
                  _NavIconBtn(
                    tooltip: s.soundEnabled ? 'Mute sound (M)' : 'Unmute (M)',
                    icon: s.soundEnabled
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    compact: isCompact,
                    onPressed: ctrl.toggleSound,
                  ),
                  if (s.chatbotEnabled) ...[
                    SizedBox(width: isCompact ? 4 : 6),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _NavIconBtn(
                          tooltip: 'AI Chatbot',
                          icon: Icons.smart_toy_rounded,
                          active: ctrl.isChatOpen,
                          compact: isCompact,
                          onPressed: () {
                            if (MediaQuery.sizeOf(context).width >= 680) {
                              ctrl.toggleChatOpen();
                            } else {
                              showChatbotSheet(context, ctrl);
                            }
                          },
                        ),
                        if (ctrl.unreadCount > 0 && !ctrl.isChatOpen)
                          Positioned(
                            right: 3,
                            top: 3,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: p.oStrong,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  SizedBox(width: isCompact ? 4 : 6),
                  _NavIconBtn(
                    tooltip: 'Settings',
                    icon: Icons.tune_rounded,
                    compact: isCompact,
                    onPressed: onOpenSettings,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIconBtn extends StatelessWidget {
  const _NavIconBtn({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.active = false,
    this.compact = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool active;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final btnSize = compact ? 34.0 : 38.0;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? p.xSoft : p.surfaceSubtle,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            width: btnSize,
            height: btnSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: active ? p.xBorder : p.borderSubtle,
              ),
            ),
            child: Icon(
              icon,
              size: compact ? 17.5 : 19,
              color: active ? p.xColor : p.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopDashboard extends StatelessWidget {
  const _DesktopDashboard({required this.controller});

  final ArenaController controller;

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left rail
              SizedBox(
                width: 295,
                child: Column(
                  children: [
                    ModeSelectorPanel(
                      mode: ctrl.settings.mode,
                      onSelectMode: ctrl.selectMode,
                    ),
                    const SizedBox(height: 14),
                    DifficultySelectorPanel(
                      difficulty: ctrl.settings.difficulty,
                      mode: ctrl.settings.mode,
                      onSelectDifficulty: ctrl.selectDifficulty,
                    ),
                    const SizedBox(height: 14),
                    ScoreboardPanel(
                      scores: ctrl.scores,
                      playerXName: ctrl.playerXName,
                      playerOName: ctrl.playerOName,
                      confirmReset: ctrl.confirmResetScore,
                      onResetScores: ctrl.requestResetScores,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Center stage
              Expanded(
                child: _CenterStage(controller: ctrl, boardMaxWidth: 460),
              ),
              const SizedBox(width: 24),
              // Right rail
              SizedBox(
                width: 300,
                child: MatchHistoryPanel(
                  history: ctrl.history,
                  confirmClear: ctrl.confirmClearHistory,
                  onClearHistory: ctrl.requestClearHistory,
                  maxHeight: 560,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabletDashboard extends StatelessWidget {
  const _TabletDashboard({required this.controller});

  final ArenaController controller;

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 90),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: _CenterStage(controller: ctrl, boardMaxWidth: 420),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    ModeSelectorPanel(
                      mode: ctrl.settings.mode,
                      onSelectMode: ctrl.selectMode,
                    ),
                    const SizedBox(height: 14),
                    DifficultySelectorPanel(
                      difficulty: ctrl.settings.difficulty,
                      mode: ctrl.settings.mode,
                      onSelectDifficulty: ctrl.selectDifficulty,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    ScoreboardPanel(
                      scores: ctrl.scores,
                      playerXName: ctrl.playerXName,
                      playerOName: ctrl.playerOName,
                      confirmReset: ctrl.confirmResetScore,
                      onResetScores: ctrl.requestResetScores,
                    ),
                    const SizedBox(height: 14),
                    MatchHistoryPanel(
                      history: ctrl.history,
                      confirmClear: ctrl.confirmClearHistory,
                      onClearHistory: ctrl.requestClearHistory,
                      maxHeight: 320,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MobileDashboard extends StatelessWidget {
  const _MobileDashboard({
    required this.controller,
    required this.activeTab,
  });

  final ArenaController controller;
  final int activeTab;

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    if (activeTab == 1) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 96),
        child: Column(
          children: [
            ModeSelectorPanel(
              mode: ctrl.settings.mode,
              onSelectMode: ctrl.selectMode,
            ),
            const SizedBox(height: 12),
            DifficultySelectorPanel(
              difficulty: ctrl.settings.difficulty,
              mode: ctrl.settings.mode,
              onSelectDifficulty: ctrl.selectDifficulty,
            ),
            const SizedBox(height: 12),
            ScoreboardPanel(
              scores: ctrl.scores,
              playerXName: ctrl.playerXName,
              playerOName: ctrl.playerOName,
              confirmReset: ctrl.confirmResetScore,
              onResetScores: ctrl.requestResetScores,
            ),
          ],
        ),
      );
    }
    if (activeTab == 2) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 96),
        child: MatchHistoryPanel(
          history: ctrl.history,
          confirmClear: ctrl.confirmClearHistory,
          onClearHistory: ctrl.requestClearHistory,
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 140),
      child: _CenterStage(controller: ctrl, boardMaxWidth: 380),
    );
  }
}

class _CenterStage extends StatelessWidget {
  const _CenterStage({
    required this.controller,
    required this.boardMaxWidth,
  });

  final ArenaController controller;
  final double boardMaxWidth;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ctrl = controller;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: boardMaxWidth),
          child: GameHeader(
            playerXName: ctrl.playerXName,
            playerOName: ctrl.playerOName,
            mode: ctrl.settings.mode,
            difficultyLabel: ctrl.activeDifficulty.label,
            currentPlayer: ctrl.currentPlayer,
            evaluation: ctrl.evaluation,
            isThinking: ctrl.isAiThinking,
            scores: ctrl.scores,
            roundNumber: ctrl.roundNumber,
            moveCount: ctrl.moveCount,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: boardMaxWidth),
          child: GameBoard(
            board: ctrl.board,
            currentPlayer: ctrl.currentPlayer,
            evaluation: ctrl.evaluation,
            isInputLocked: ctrl.isInputLocked,
            hintedIndex: ctrl.hintedIndex,
            animationsEnabled: ctrl.settings.animationsEnabled,
            loseShakeKey: ctrl.loseShakeKey,
            onCellTap: ctrl.handleCellTap,
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: boardMaxWidth),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 9,
            runSpacing: 9,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [p.xColor, p.accentIndigo],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: p.xGlow.withOpacity(0.45),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: ctrl.startNewGame,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11.5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.play_arrow_rounded,
                              size: 19, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            'New Game',
                            style: context.displayText(
                              size: 13.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: (ctrl.moveCount == 0 &&
                        !ctrl.evaluation.isTerminal &&
                        !ctrl.isAiThinking)
                    ? null
                    : ctrl.restartCurrentRound,
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.textPrimary,
                  backgroundColor: p.surfaceCard,
                  side: BorderSide(color: p.borderStrong),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 11.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'Restart',
                  style: context.bodyText(
                    size: 13,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: ctrl.scores.totalGames == 0
                    ? null
                    : ctrl.requestResetScores,
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.dangerColor,
                  backgroundColor: ctrl.confirmResetScore
                      ? p.dangerSoft
                      : p.surfaceCard,
                  side: BorderSide(
                    color: ctrl.confirmResetScore
                        ? p.dangerColor
                        : p.dangerBorder,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(
                  ctrl.confirmResetScore ? 'Confirm?' : 'Reset Score',
                  style: context.bodyText(
                    size: 13,
                    color: p.dangerColor,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileTabBar extends StatelessWidget {
  const _MobileTabBar({
    required this.activeTab,
    required this.historyCount,
    required this.onSelect,
  });

  final int activeTab;
  final int historyCount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: p.isDark
                    ? Colors.black.withOpacity(0.45)
                    : const Color(0xFF1E3A5F).withOpacity(0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.surfaceCardStrong,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.borderStrong),
                ),
                child: Row(
                  children: [
                    _TabItem(
                      label: 'Arena',
                      icon: Icons.grid_3x3_rounded,
                      active: activeTab == 0,
                      onTap: () => onSelect(0),
                    ),
                    _TabItem(
                      label: 'Mode & Score',
                      icon: Icons.emoji_events_rounded,
                      active: activeTab == 1,
                      onTap: () => onSelect(1),
                    ),
                    _TabItem(
                      label: historyCount > 0
                          ? 'History ($historyCount)'
                          : 'History',
                      icon: Icons.history_rounded,
                      active: activeTab == 2,
                      onTap: () => onSelect(2),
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

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? p.xSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: active ? p.xColor : p.textMuted,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.bodyText(
                  size: 11,
                  color: active ? p.xColor : p.textMuted,
                  weight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.borderSubtle)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Wrap(
            spacing: 14,
            children: [
              _KbdHint(keys: '1-9', label: 'Place mark'),
              _KbdHint(keys: 'R', label: 'Restart'),
              _KbdHint(keys: 'N', label: 'New'),
              _KbdHint(keys: 'M', label: 'Mute'),
            ],
          ),
          Text(
            'OX Arena · Flutter · Unbeatable Minimax AI',
            style: context.bodyText(size: 11.5, color: p.textFaint),
          ),
        ],
      ),
    );
  }
}

class _KbdHint extends StatelessWidget {
  const _KbdHint({required this.keys, required this.label});

  final String keys;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: p.borderStrong),
          ),
          child: Text(
            keys,
            style: context.displayText(size: 10.5, color: p.textSecondary),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: context.bodyText(size: 11, color: p.textMuted)),
      ],
    );
  }
}
