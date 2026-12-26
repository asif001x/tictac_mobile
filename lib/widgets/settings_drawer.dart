import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../state/arena_controller.dart';
import '../theme/arena_theme.dart';

class SettingsDrawerContent extends StatefulWidget {
  const SettingsDrawerContent({super.key, required this.controller});

  final ArenaController controller;

  @override
  State<SettingsDrawerContent> createState() => _SettingsDrawerContentState();
}

class _SettingsDrawerContentState extends State<SettingsDrawerContent> {
  late final TextEditingController _xCtrl;
  late final TextEditingController _oCtrl;

  @override
  void initState() {
    super.initState();
    _xCtrl = TextEditingController(text: widget.controller.settings.playerXName);
    _oCtrl = TextEditingController(text: widget.controller.settings.playerOName);
  }

  @override
  void dispose() {
    _xCtrl.dispose();
    _oCtrl.dispose();
    super.dispose();
  }

  void _syncNames() {
    final xName = sanitizePlayerName(_xCtrl.text, 'Player X');
    final oName = sanitizePlayerName(_oCtrl.text, 'Player O');
    widget.controller.updateSetting(
      (s) => s.copyWith(playerXName: xName, playerOName: oName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final s = ctrl.settings;
        return Container(
          color: p.surfaceModal,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 12, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: p.xSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.tune_rounded,
                            size: 18, color: p.xColor),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Game Settings',
                          style: context.displayText(size: 17),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: p.borderSubtle),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      const _SectionTitle('Players'),
                      const SizedBox(height: 10),
                      _NameField(
                        label: 'Player X Name',
                        controller: _xCtrl,
                        accent: p.xColor,
                        onChanged: (_) => _syncNames(),
                      ),
                      const SizedBox(height: 10),
                      _NameField(
                        label: 'Player O Name (PvP)',
                        controller: _oCtrl,
                        accent: p.oColor,
                        onChanged: (_) => _syncNames(),
                      ),
                      const SizedBox(height: 18),
                      const _SectionTitle('Starting Player'),
                      const SizedBox(height: 10),
                      Row(
                        children: StarterMode.values.map((m) {
                          final selected = s.starterMode == m;
                          final label = switch (m) {
                            StarterMode.x => 'X First',
                            StarterMode.o => 'O First',
                            StarterMode.alternate => 'Alternate',
                          };
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: m == StarterMode.alternate ? 0 : 8,
                              ),
                              child: InkWell(
                                onTap: () => ctrl.updateSetting(
                                  (cur) => cur.copyWith(starterMode: m),
                                ),
                                borderRadius: BorderRadius.circular(11),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected ? p.xSoft : p.surfaceSubtle,
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color:
                                          selected ? p.xBorder : p.borderSubtle,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      label,
                                      style: context.bodyText(
                                        size: 12,
                                        color: selected
                                            ? p.xColor
                                            : p.textSecondary,
                                        weight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      const _SectionTitle('Appearance & Effects'),
                      const SizedBox(height: 8),
                      _ToggleRow(
                        label: 'Dark Theme',
                        description: 'Switch between crisp light and neon dark',
                        value: s.isDarkMode,
                        onChanged: (v) => ctrl.updateSetting(
                          (cur) => cur.copyWith(isDarkMode: v),
                        ),
                      ),
                      _ToggleRow(
                        label: 'Sound Effects',
                        description: 'Synthesized chimes for moves and outcomes',
                        value: s.soundEnabled,
                        onChanged: (v) => ctrl.updateSetting(
                          (cur) => cur.copyWith(soundEnabled: v),
                        ),
                      ),
                      if (s.soundEnabled)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(Icons.volume_down_rounded,
                                  size: 18, color: p.textMuted),
                              Expanded(
                                child: Slider(
                                  value: s.soundVolume,
                                  min: 0,
                                  max: 1,
                                  activeColor: p.xColor,
                                  onChanged: (v) => ctrl.updateSetting(
                                    (cur) => cur.copyWith(soundVolume: v),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 38,
                                child: Text(
                                  '${(s.soundVolume * 100).round()}%',
                                  textAlign: TextAlign.right,
                                  style: context.bodyText(
                                    size: 11.5,
                                    color: p.textMuted,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      _ToggleRow(
                        label: 'Confetti Burst',
                        description: 'Celebration cannons on wins',
                        value: s.confettiEnabled,
                        onChanged: (v) => ctrl.updateSetting(
                          (cur) => cur.copyWith(confettiEnabled: v),
                        ),
                      ),
                      _ToggleRow(
                        label: 'Animations',
                        description: 'Stroke-draw marks, orb drift & win pulse',
                        value: s.animationsEnabled,
                        onChanged: (v) => ctrl.updateSetting(
                          (cur) => cur.copyWith(animationsEnabled: v),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const _SectionTitle('Bilingual AI Chatbot'),
                      const SizedBox(height: 8),
                      _ToggleRow(
                        label: 'Enable Chatbot',
                        description: 'Show floating assistant with live hints',
                        value: s.chatbotEnabled,
                        onChanged: (v) => ctrl.updateSetting(
                          (cur) => cur.copyWith(chatbotEnabled: v),
                        ),
                      ),
                      if (s.chatbotEnabled) ...[
                        _ToggleRow(
                          label: 'Auto Reactions',
                          description:
                              'Comment on blocks, forks, openings & results',
                          value: s.botAutoReact,
                          onChanged: (v) => ctrl.updateSetting(
                            (cur) => cur.copyWith(botAutoReact: v),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniOptionButton(
                                label: 'English (EN)',
                                selected: s.botLanguage == BotLanguage.en,
                                onTap: () =>
                                    ctrl.changeBotLanguage(BotLanguage.en),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniOptionButton(
                                label: 'বাংলা (BN)',
                                selected: s.botLanguage == BotLanguage.bn,
                                onTap: () =>
                                    ctrl.changeBotLanguage(BotLanguage.bn),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: BotPersona.values.map((persona) {
                            final info = ArenaConstants.personas[persona]!;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: persona == BotPersona.sassy ? 0 : 6,
                                ),
                                child: _MiniOptionButton(
                                  label: info.label(s.botLanguage),
                                  selected: s.botPersona == persona,
                                  onTap: () => ctrl.changeBotPersona(persona),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 22),
                      const _SectionTitle('Data & Reset'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: ctrl.scores.totalGames == 0
                                  ? null
                                  : ctrl.resetScoresNow,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: p.dangerColor,
                                side: BorderSide(color: p.dangerBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              child: const Text('Reset Scores'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: ctrl.history.isEmpty
                                  ? null
                                  : ctrl.clearHistoryNow,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: p.dangerColor,
                                side: BorderSide(color: p.dangerBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              child: const Text('Clear History'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            ctrl.resetAllSettings();
                            _xCtrl.text = ctrl.settings.playerXName;
                            _oCtrl.text = ctrl.settings.playerOName;
                          },
                          child: Text(
                            'Restore Default Settings',
                            style: context.bodyText(
                              size: 12.5,
                              color: p.textMuted,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text(
      text.toUpperCase(),
      style: context.displayText(
        size: 11,
        color: p.textFaint,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({
    required this.label,
    required this.controller,
    required this.accent,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final Color accent;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TextField(
      controller: controller,
      maxLength: 16,
      onChanged: onChanged,
      style: context.bodyText(size: 13.5, weight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: context.bodyText(size: 12, color: p.textMuted),
        counterText: '',
        filled: true,
        fillColor: p.surfaceSubtle,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.bodyText(size: 13.5, weight: FontWeight.w600),
                ),
                Text(
                  description,
                  style: context.bodyText(size: 11.2, color: p.textMuted),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: p.xColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _MiniOptionButton extends StatelessWidget {
  const _MiniOptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? p.oSoft : p.surfaceSubtle,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? p.oBorder : p.borderSubtle,
          ),
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.bodyText(
              size: 11.5,
              color: selected ? p.oColor : p.textSecondary,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
