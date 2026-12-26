import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../state/arena_controller.dart';
import '../theme/arena_theme.dart';
import 'game_header.dart';
import 'glass_panel.dart';

class ChatbotDock extends StatelessWidget {
  const ChatbotDock({super.key, required this.controller});

  final ArenaController controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ctrl = controller;
    if (!ctrl.settings.chatbotEnabled) return const SizedBox.shrink();

    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 680;
    final isMobile = size.width < 720;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final persona = ctrl.activePersona;
    final lang = ctrl.settings.botLanguage;

    return Positioned(
      right: 16,
      bottom: (isMobile ? 92.0 : 18.0) + bottomInset,
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (ctrl.isChatOpen && isWide) ...[
              SizedBox(
                width: 360,
                height: 490,
                child: _ChatbotCard(controller: ctrl),
              ),
              const SizedBox(height: 12),
            ],
            if (!ctrl.isChatOpen && ctrl.toastText.isNotEmpty) ...[
              GestureDetector(
                onTap: () {
                  if (isWide) {
                    ctrl.setChatOpen(true);
                  } else {
                    showChatbotSheet(context, ctrl);
                  }
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 270),
                  child: GlassPanel(
                    borderRadius: 16,
                    strong: true,
                    borderColor: p.xBorder,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                persona.name(lang),
                                style: context.displayText(
                                  size: 11.5,
                                  color: p.xColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ctrl.toastText,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.bodyText(
                                  size: 11.8,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: ctrl.dismissToast,
                          child: Icon(Icons.close_rounded,
                              size: 16, color: p.textFaint),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Stack(
              clipBehavior: Clip.none,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: ctrl.isChatOpen
                          ? [p.oColor, p.oStrong]
                          : [p.xColor, p.accentIndigo],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (ctrl.isChatOpen ? p.oGlow : p.xGlow)
                            .withOpacity(0.55),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        if (isWide) {
                          ctrl.toggleChatOpen();
                        } else {
                          showChatbotSheet(context, ctrl);
                        }
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ctrl.isChatOpen ? 15 : 15,
                          vertical: 13,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              ctrl.isChatOpen
                                  ? Icons.close_rounded
                                  : Icons.auto_awesome_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                            if (!ctrl.isChatOpen) ...[
                              const SizedBox(width: 7),
                              Text(
                                'AI',
                                style: context.displayText(
                                  size: 13.5,
                                  color: Colors.white,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (!ctrl.isChatOpen && ctrl.unreadCount > 0)
                  Positioned(
                    right: -4,
                    top: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: p.oStrong,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.bgBase, width: 1.8),
                      ),
                      child: Text(
                        ctrl.unreadCount > 9 ? '9+' : '${ctrl.unreadCount}',
                        style: context.displayText(
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
    );
  }
}

Future<void> showChatbotSheet(
    BuildContext context, ArenaController controller) async {
  controller.setChatOpen(true);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(ctx).height * 0.72,
        child: _ChatbotCard(
          controller: controller,
          isSheet: true,
          onClose: () => Navigator.of(ctx).pop(),
        ),
      ),
    ),
  );
  controller.setChatOpen(false);
}

class _ChatbotCard extends StatefulWidget {
  const _ChatbotCard({
    required this.controller,
    this.isSheet = false,
    this.onClose,
  });

  final ArenaController controller;
  final bool isSheet;
  final VoidCallback? onClose;

  @override
  State<_ChatbotCard> createState() => _ChatbotCardState();
}

class _ChatbotCardState extends State<_ChatbotCard> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send([String? text]) {
    final value = text ?? _inputCtrl.text;
    if (value.trim().isEmpty) return;
    widget.controller.sendUserMessage(value);
    if (text == null) _inputCtrl.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final lang = ctrl.settings.botLanguage;
        final persona = ctrl.activePersona;
        final prompts = lang == BotLanguage.bn
            ? ArenaConstants.quickPromptsBn
            : ArenaConstants.quickPromptsEn;
        _scrollToBottom();

        return GlassPanel(
          borderRadius: widget.isSheet ? 26 : 22,
          strong: true,
          borderColor: p.borderStrong,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [p.xSoft, p.oSoft],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.borderStrong),
                          ),
                          child: Icon(Icons.smart_toy_rounded,
                              size: 20, color: p.xColor),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: p.successColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: p.bgElevated, width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            persona.name(lang),
                            style: context.displayText(size: 14),
                          ),
                          Text(
                            persona.tagline(lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                context.bodyText(size: 11, color: p.textMuted),
                          ),
                        ],
                      ),
                    ),
                    // Language toggle pill
                    InkWell(
                      onTap: () => ctrl.changeBotLanguage(
                        lang == BotLanguage.bn ? BotLanguage.en : BotLanguage.bn,
                      ),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.surfaceSubtle,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: p.borderStrong),
                        ),
                        child: Text(
                          lang == BotLanguage.bn ? 'বাংলা' : 'EN',
                          style: context.bodyText(
                            size: 11,
                            color: p.xColor,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: ctrl.confirmClearChat
                          ? 'Tap again to clear'
                          : 'Clear chat',
                      onPressed: ctrl.requestClearChat,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.delete_sweep_rounded,
                        size: 19,
                        color: ctrl.confirmClearChat
                            ? p.dangerColor
                            : p.textMuted,
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onClose ?? () => ctrl.setChatOpen(false),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.close_rounded,
                          size: 20, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              // Persona bar
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Row(
                  children: BotPersona.values.map((id) {
                    final info = ArenaConstants.personas[id]!;
                    final active = ctrl.settings.botPersona == id;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: id == BotPersona.sassy ? 0 : 6,
                        ),
                        child: InkWell(
                          onTap: () => ctrl.changeBotPersona(id),
                          borderRadius: BorderRadius.circular(999),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            decoration: BoxDecoration(
                              color: active ? p.xSoft : p.surfaceSubtle,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: active ? p.xBorder : p.borderSubtle,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                info.label(lang),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.bodyText(
                                  size: 11,
                                  color: active ? p.xColor : p.textMuted,
                                  weight:
                                      active ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Divider(height: 1, color: p.borderSubtle),
              // Messages
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(12),
                  itemCount:
                      ctrl.messages.length + (ctrl.isBotTyping ? 1 : 0),
                  itemBuilder: (context, idx) {
                    if (idx == ctrl.messages.length) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: p.surfaceSubtle,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.borderSubtle),
                          ),
                          child: ThinkingDots(color: p.xColor),
                        ),
                      );
                    }
                    final msg = ctrl.messages[idx];
                    return Align(
                      alignment: msg.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 270),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: msg.isUser ? p.xColor : p.surfaceSubtle,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(14),
                            topRight: const Radius.circular(14),
                            bottomLeft:
                                Radius.circular(msg.isUser ? 14 : 4),
                            bottomRight:
                                Radius.circular(msg.isUser ? 4 : 14),
                          ),
                          border: msg.isUser
                              ? null
                              : Border.all(
                                  color: msg.hintIndex != null
                                      ? p.drawBorder
                                      : p.borderSubtle,
                                ),
                        ),
                        child: Column(
                          crossAxisAlignment: msg.isUser
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.text,
                              style: context.bodyText(
                                size: 12.6,
                                color: msg.isUser
                                    ? Colors.white
                                    : p.textPrimary,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${msg.isUser ? (lang == BotLanguage.bn ? 'তুমি' : 'You') : (msg.botName ?? persona.name(lang))} · ${formatClockTime(msg.timestamp)}',
                              style: context.bodyText(
                                size: 9.8,
                                color: msg.isUser
                                    ? Colors.white70
                                    : p.textFaint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Quick chips
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: prompts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (context, idx) {
                    final qp = prompts[idx];
                    return ActionChip(
                      backgroundColor: p.surfaceSubtle,
                      side: BorderSide(color: p.borderSubtle),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      label: Text(
                        qp.label,
                        style: context.bodyText(
                          size: 11.5,
                          color: p.textSecondary,
                          weight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => _send(qp.text),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              // Input form
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        maxLength: 180,
                        onSubmitted: (_) => _send(),
                        style: context.bodyText(size: 13),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: lang == BotLanguage.bn
                              ? '${persona.name(lang)}-কে কিছু জিজ্ঞাসা করো...'
                              : 'Ask ${persona.name(lang)} anything...',
                          hintStyle:
                              context.bodyText(size: 12.5, color: p.textFaint),
                          filled: true,
                          fillColor: p.surfaceSubtle,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: p.borderSubtle),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                BorderSide(color: p.xColor, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 42,
                      width: 42,
                      child: FilledButton(
                        onPressed: _send,
                        style: FilledButton.styleFrom(
                          backgroundColor: p.xColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Icon(Icons.send_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
