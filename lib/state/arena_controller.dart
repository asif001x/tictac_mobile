import 'dart:async';

import 'package:flutter/foundation.dart';

import '../engine/ai_engine.dart';
import '../engine/chatbot_engine.dart';
import '../engine/game_logic.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';

class ArenaController extends ChangeNotifier {
  ArenaController({
    required StorageService storage,
    SoundService? sound,
  })  : _storage = storage,
        _sound = sound ?? SoundService() {
    _settings = _storage.loadSettings();
    _scores = _storage.loadScores();
    _history = _storage.loadHistory();
    _messages = _storage.loadChat();
    if (_messages.isEmpty) {
      _messages = [
        _createBotMessage(
          ChatbotEngine.personaGreeting(
            _settings.botPersona,
            _settings.botLanguage,
          ),
        ),
      ];
    }
    _roundStarter = _resolveStarter(_settings.starterMode, PlayerMark.x);
    _currentPlayer = _roundStarter;
    _board = GameLogic.emptyBoard();
    _evaluation = GameEvaluation.ongoing;
    _roundStartTime = DateTime.now().millisecondsSinceEpoch;
    _scheduleAiIfNeeded();
  }

  final StorageService _storage;
  final SoundService _sound;

  late AppSettings _settings;
  late ScoreState _scores;
  late List<MatchRecord> _history;
  late List<ChatMessage> _messages;

  late List<PlayerMark?> _board;
  late PlayerMark _roundStarter;
  late PlayerMark _currentPlayer;
  late GameEvaluation _evaluation;

  int _roundNumber = 1;
  int _roundStartTime = 0;
  int _lastDurationMs = 0;
  int _confettiKey = 0;
  int _loseShakeKey = 0;

  bool _isAiThinking = false;
  bool _showResultDialog = false;
  bool _isChatOpen = false;
  bool _isBotTyping = false;
  int _unreadCount = 0;
  String _toastText = '';
  int? _hintedIndex;

  bool _confirmResetScore = false;
  bool _confirmClearHistory = false;
  bool _confirmClearChat = false;

  Timer? _aiTimer;
  Timer? _resultTimer;
  Timer? _hintTimer;
  Timer? _typingTimer;
  Timer? _toastTimer;
  Timer? _resetScoreTimer;
  Timer? _clearHistoryTimer;
  Timer? _clearChatTimer;

  // Getters
  AppSettings get settings => _settings;
  ScoreState get scores => _scores;
  List<MatchRecord> get history => List.unmodifiable(_history);
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  List<PlayerMark?> get board => List.unmodifiable(_board);
  PlayerMark get currentPlayer => _currentPlayer;
  GameEvaluation get evaluation => _evaluation;
  int get roundNumber => _roundNumber;
  int get moveCount => GameLogic.moveCount(_board);
  int get lastDurationMs => _lastDurationMs;
  int get confettiKey => _confettiKey;
  int get loseShakeKey => _loseShakeKey;
  bool get isAiThinking => _isAiThinking;
  bool get showResultDialog => _showResultDialog;
  bool get isChatOpen => _isChatOpen;
  bool get isBotTyping => _isBotTyping;
  int get unreadCount => _unreadCount;
  String get toastText => _toastText;
  int? get hintedIndex => _hintedIndex;
  bool get confirmResetScore => _confirmResetScore;
  bool get confirmClearHistory => _confirmClearHistory;
  bool get confirmClearChat => _confirmClearChat;

  String get playerXName =>
      sanitizePlayerName(_settings.playerXName, 'Player X');

  String get playerOName => _settings.mode == GameMode.pvc
      ? ArenaConstants.aiBotName
      : sanitizePlayerName(_settings.playerOName, 'Player O');

  bool get isInputLocked =>
      _evaluation.isTerminal ||
      _isAiThinking ||
      (_settings.mode == GameMode.pvc && _currentPlayer == PlayerMark.o);

  PersonaInfo get activePersona =>
      ArenaConstants.personas[_settings.botPersona]!;

  DifficultyInfo get activeDifficulty =>
      ArenaConstants.difficulties[_settings.difficulty]!;

  PlayerMark _resolveStarter(StarterMode mode, PlayerMark fallback) {
    if (mode == StarterMode.o) return PlayerMark.o;
    if (mode == StarterMode.x) return PlayerMark.x;
    return fallback;
  }

  String _makeId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  ChatMessage _createBotMessage(String text, {int? hintIndex}) {
    final info = activePersona;
    return ChatMessage(
      id: _makeId('bot'),
      sender: 'bot',
      text: text,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      botName: info.name(_settings.botLanguage),
      hintIndex: hintIndex,
    );
  }

  void _pushBotMessage(String text, {int? hintIndex, bool showToast = false}) {
    final msg = _createBotMessage(text, hintIndex: hintIndex);
    _messages = [..._messages, msg];
    if (_messages.length > ArenaConstants.maxChatMessages) {
      _messages =
          _messages.sublist(_messages.length - ArenaConstants.maxChatMessages);
    }
    _storage.saveChat(_messages);

    if (!_isChatOpen && _settings.chatbotEnabled) {
      _unreadCount += 1;
      if (showToast) {
        _toastText = text;
        _toastTimer?.cancel();
        _toastTimer = Timer(const Duration(seconds: 5), () {
          _toastText = '';
          notifyListeners();
        });
      }
    }
    notifyListeners();
  }

  void _setHint(int? idx) {
    _hintTimer?.cancel();
    _hintedIndex = idx;
    if (idx != null) {
      _hintTimer = Timer(const Duration(seconds: 4), () {
        _hintedIndex = null;
        notifyListeners();
      });
    }
  }

  void handleCellTap(int index) {
    if (index < 0 || index > 8) return;
    if (isInputLocked) return;
    if (_board[index] != null) return;
    _commitMove(index, _currentPlayer);
  }

  void _commitMove(int index, PlayerMark actor) {
    final before = List<PlayerMark?>.from(_board);
    _board[index] = actor;
    _setHint(null);
    _sound.playMove(actor, _settings.soundEnabled, _settings.soundVolume);

    final eval = GameLogic.evaluateBoard(_board);
    _evaluation = eval;

    if (eval.isTerminal) {
      _finishRound(eval);
    } else {
      _currentPlayer = actor.opponent;
      if (_settings.chatbotEnabled && _settings.botAutoReact) {
        final reaction = ChatbotEngine.reactToMove(
          boardBefore: before,
          boardAfter: _board,
          moveIndex: index,
          actor: actor,
          mode: _settings.mode,
          persona: _settings.botPersona,
          lang: _settings.botLanguage,
          playerXName: playerXName,
          playerOName: playerOName,
        );
        if (reaction != null) {
          _pushBotMessage(reaction, showToast: !_isChatOpen);
        }
      }
      _scheduleAiIfNeeded();
    }
    notifyListeners();
  }

  void _finishRound(GameEvaluation eval) {
    _aiTimer?.cancel();
    _isAiThinking = false;
    _lastDurationMs =
        (DateTime.now().millisecondsSinceEpoch - _roundStartTime).clamp(0, 9999999);

    // Update scores & streak
    var xWins = _scores.xWins;
    var oWins = _scores.oWins;
    var draws = _scores.draws;
    PlayerMark? streakWinner = _scores.streakWinner;
    var streakCount = _scores.streakCount;

    if (eval.isDraw) {
      draws += 1;
      streakWinner = null;
      streakCount = 0;
      _sound.playDraw(_settings.soundEnabled, _settings.soundVolume);
    } else if (eval.winner == PlayerMark.x) {
      xWins += 1;
      streakCount = streakWinner == PlayerMark.x ? streakCount + 1 : 1;
      streakWinner = PlayerMark.x;
      _confettiKey += 1;
      _sound.playWin(_settings.soundEnabled, _settings.soundVolume);
    } else {
      oWins += 1;
      streakCount = streakWinner == PlayerMark.o ? streakCount + 1 : 1;
      streakWinner = PlayerMark.o;
      if (_settings.mode == GameMode.pvc) {
        _loseShakeKey += 1;
        _sound.playLose(_settings.soundEnabled, _settings.soundVolume);
      } else {
        _confettiKey += 1;
        _sound.playWin(_settings.soundEnabled, _settings.soundVolume);
      }
    }

    _scores = ScoreState(
      xWins: xWins,
      oWins: oWins,
      draws: draws,
      streakWinner: streakWinner,
      streakCount: streakCount,
    );
    _storage.saveScores(_scores);

    final record = MatchRecord(
      id: _makeId('match'),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      board: List<PlayerMark?>.from(_board),
      winner: eval.winner,
      isDraw: eval.isDraw,
      mode: _settings.mode,
      difficulty: _settings.difficulty,
      playerXName: playerXName,
      playerOName: playerOName,
      moveCount: GameLogic.moveCount(_board),
      durationMs: _lastDurationMs,
    );
    _history = [record, ..._history].take(ArenaConstants.maxHistory).toList();
    _storage.saveHistory(_history);

    if (_settings.chatbotEnabled && _settings.botAutoReact) {
      final reaction = ChatbotEngine.reactToRoundEnd(
        eval: eval,
        mode: _settings.mode,
        difficulty: _settings.difficulty,
        persona: _settings.botPersona,
        lang: _settings.botLanguage,
        playerXName: playerXName,
        playerOName: playerOName,
        streakCount: streakCount,
      );
      _pushBotMessage(reaction, showToast: !_isChatOpen);
    }

    _resultTimer?.cancel();
    _resultTimer = Timer(const Duration(milliseconds: 520), () {
      _showResultDialog = true;
      notifyListeners();
    });
  }

  void _scheduleAiIfNeeded() {
    _aiTimer?.cancel();
    if (_evaluation.isTerminal ||
        _settings.mode != GameMode.pvc ||
        _currentPlayer != PlayerMark.o) {
      _isAiThinking = false;
      return;
    }
    _isAiThinking = true;
    final delay = switch (_settings.difficulty) {
      Difficulty.easy => 320,
      Difficulty.medium => 410,
      Difficulty.hard => 480,
    };
    _aiTimer = Timer(Duration(milliseconds: delay), () {
      _isAiThinking = false;
      if (_evaluation.isTerminal ||
          _settings.mode != GameMode.pvc ||
          _currentPlayer != PlayerMark.o) {
        notifyListeners();
        return;
      }
      final idx = AiEngine.chooseMove(
        _board,
        difficulty: _settings.difficulty,
        aiMark: PlayerMark.o,
      );
      if (idx >= 0 && _board[idx] == null) {
        _commitMove(idx, PlayerMark.o);
      } else {
        notifyListeners();
      }
    });
  }

  void startNewGame() {
    _aiTimer?.cancel();
    _resultTimer?.cancel();
    _showResultDialog = false;
    _setHint(null);
    _sound.playReset(_settings.soundEnabled, _settings.soundVolume);

    final nextStarter = _settings.starterMode == StarterMode.alternate
        ? (_evaluation.isTerminal ? _roundStarter.opponent : _roundStarter)
        : _resolveStarter(_settings.starterMode, PlayerMark.x);

    _roundStarter = nextStarter;
    _currentPlayer = nextStarter;
    _board = GameLogic.emptyBoard();
    _evaluation = GameEvaluation.ongoing;
    _roundNumber += 1;
    _roundStartTime = DateTime.now().millisecondsSinceEpoch;
    _scheduleAiIfNeeded();
    notifyListeners();
  }

  void restartCurrentRound() {
    _aiTimer?.cancel();
    _resultTimer?.cancel();
    _showResultDialog = false;
    _setHint(null);
    _sound.playReset(_settings.soundEnabled, _settings.soundVolume);

    _board = GameLogic.emptyBoard();
    _evaluation = GameEvaluation.ongoing;
    _currentPlayer = _roundStarter;
    _roundStartTime = DateTime.now().millisecondsSinceEpoch;
    _scheduleAiIfNeeded();
    notifyListeners();
  }

  void closeResultDialog() {
    _showResultDialog = false;
    notifyListeners();
  }

  void updateSetting(AppSettings Function(AppSettings current) transform,
      {bool restartIfModeChanged = false}) {
    final prev = _settings;
    _settings = transform(prev);
    _storage.saveSettings(_settings);

    if (restartIfModeChanged ||
        prev.mode != _settings.mode ||
        prev.difficulty != _settings.difficulty ||
        prev.starterMode != _settings.starterMode) {
      if (prev.mode != _settings.mode ||
          prev.difficulty != _settings.difficulty) {
        _roundStarter = _resolveStarter(_settings.starterMode, PlayerMark.x);
        _board = GameLogic.emptyBoard();
        _evaluation = GameEvaluation.ongoing;
        _currentPlayer = _roundStarter;
        _showResultDialog = false;
        _setHint(null);
        _roundStartTime = DateTime.now().millisecondsSinceEpoch;
        _scheduleAiIfNeeded();
      }
    }

    if (!_settings.chatbotEnabled) {
      _isChatOpen = false;
      _toastText = '';
    }
    notifyListeners();
  }

  void toggleTheme() {
    _sound.playClick(_settings.soundEnabled, _settings.soundVolume);
    updateSetting((s) => s.copyWith(isDarkMode: !s.isDarkMode));
  }

  void toggleSound() {
    final next = !_settings.soundEnabled;
    updateSetting((s) => s.copyWith(soundEnabled: next));
    if (next) _sound.playClick(true, _settings.soundVolume);
  }

  void selectMode(GameMode mode) {
    if (_settings.mode == mode) return;
    _sound.playClick(_settings.soundEnabled, _settings.soundVolume);
    updateSetting((s) => s.copyWith(mode: mode));
  }

  void selectDifficulty(Difficulty diff) {
    if (_settings.difficulty == diff) return;
    _sound.playClick(_settings.soundEnabled, _settings.soundVolume);
    updateSetting((s) => s.copyWith(difficulty: diff));
  }

  void requestResetScores() {
    if (!_confirmResetScore) {
      _confirmResetScore = true;
      _resetScoreTimer?.cancel();
      _resetScoreTimer = Timer(const Duration(seconds: 3), () {
        _confirmResetScore = false;
        notifyListeners();
      });
      notifyListeners();
      return;
    }
    resetScoresNow();
  }

  void resetScoresNow() {
    _resetScoreTimer?.cancel();
    _confirmResetScore = false;
    _sound.playClick(_settings.soundEnabled, _settings.soundVolume);
    _scores = const ScoreState();
    _storage.saveScores(_scores);
    notifyListeners();
  }

  void requestClearHistory() {
    if (!_confirmClearHistory) {
      _confirmClearHistory = true;
      _clearHistoryTimer?.cancel();
      _clearHistoryTimer = Timer(const Duration(seconds: 3), () {
        _confirmClearHistory = false;
        notifyListeners();
      });
      notifyListeners();
      return;
    }
    clearHistoryNow();
  }

  void clearHistoryNow() {
    _clearHistoryTimer?.cancel();
    _confirmClearHistory = false;
    _sound.playClick(_settings.soundEnabled, _settings.soundVolume);
    _history = [];
    _storage.saveHistory(_history);
    notifyListeners();
  }

  void resetAllSettings() {
    _sound.playReset(_settings.soundEnabled, _settings.soundVolume);
    _settings = const AppSettings();
    _storage.saveSettings(_settings);
    _roundStarter = _resolveStarter(_settings.starterMode, PlayerMark.x);
    _board = GameLogic.emptyBoard();
    _evaluation = GameEvaluation.ongoing;
    _currentPlayer = _roundStarter;
    _showResultDialog = false;
    _setHint(null);
    _roundStartTime = DateTime.now().millisecondsSinceEpoch;
    _scheduleAiIfNeeded();
    notifyListeners();
  }

  // Chatbot actions
  void setChatOpen(bool open) {
    if (!_settings.chatbotEnabled) return;
    _isChatOpen = open;
    if (open) {
      _unreadCount = 0;
      _toastText = '';
    }
    notifyListeners();
  }

  void toggleChatOpen() => setChatOpen(!_isChatOpen);

  void dismissToast() {
    _toastText = '';
    notifyListeners();
  }

  void changeBotPersona(BotPersona persona) {
    if (_settings.botPersona == persona) return;
    _sound.playClick(_settings.soundEnabled, _settings.soundVolume);
    updateSetting((s) => s.copyWith(botPersona: persona));
    _pushBotMessage(
      ChatbotEngine.personaGreeting(persona, _settings.botLanguage),
    );
  }

  void changeBotLanguage(BotLanguage lang) {
    if (_settings.botLanguage == lang) return;
    _sound.playClick(_settings.soundEnabled, _settings.soundVolume);
    updateSetting((s) => s.copyWith(botLanguage: lang));
    _pushBotMessage(
      lang == BotLanguage.bn
          ? 'বাংলা মোড চালু! হিন্ট, জোক, রোস্ট বা স্কোর — যা খুশি জিজ্ঞাসা করো!'
          : 'English mode enabled! Ask me for a hint, a joke, a roast, or the score!',
    );
  }

  void requestClearChat() {
    if (!_confirmClearChat) {
      _confirmClearChat = true;
      _clearChatTimer?.cancel();
      _clearChatTimer = Timer(const Duration(seconds: 3), () {
        _confirmClearChat = false;
        notifyListeners();
      });
      notifyListeners();
      return;
    }
    _clearChatTimer?.cancel();
    _confirmClearChat = false;
    _messages = [
      _createBotMessage(
        ChatbotEngine.personaGreeting(
          _settings.botPersona,
          _settings.botLanguage,
        ),
      ),
    ];
    _storage.saveChat(_messages);
    notifyListeners();
  }

  void sendUserMessage(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return;
    _sound.playClick(_settings.soundEnabled, _settings.soundVolume);

    final userMsg = ChatMessage(
      id: _makeId('user'),
      sender: 'user',
      text: trimmed,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    _messages = [..._messages, userMsg];
    if (_messages.length > ArenaConstants.maxChatMessages) {
      _messages =
          _messages.sublist(_messages.length - ArenaConstants.maxChatMessages);
    }
    _storage.saveChat(_messages);

    _isBotTyping = true;
    notifyListeners();

    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(milliseconds: 420), () {
      _isBotTyping = false;
      final res = ChatbotEngine.reply(
        rawInput: trimmed,
        board: _board,
        currentPlayer: _currentPlayer,
        mode: _settings.mode,
        difficulty: _settings.difficulty,
        scores: _scores,
        playerXName: playerXName,
        playerOName: playerOName,
        persona: _settings.botPersona,
        lang: _settings.botLanguage,
      );
      if (res.hintIndex != null) {
        _setHint(res.hintIndex);
      }
      _pushBotMessage(res.text, hintIndex: res.hintIndex);
    });
  }

  @override
  void dispose() {
    _aiTimer?.cancel();
    _resultTimer?.cancel();
    _hintTimer?.cancel();
    _typingTimer?.cancel();
    _toastTimer?.cancel();
    _resetScoreTimer?.cancel();
    _clearHistoryTimer?.cancel();
    _clearChatTimer?.cancel();
    _sound.dispose();
    super.dispose();
  }
}
