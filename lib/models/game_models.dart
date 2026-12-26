import 'dart:convert';

enum PlayerMark {
  x('X'),
  o('O');

  const PlayerMark(this.code);
  final String code;

  PlayerMark get opponent => this == PlayerMark.x ? PlayerMark.o : PlayerMark.x;

  static PlayerMark? fromCode(String? code) {
    if (code == 'X') return PlayerMark.x;
    if (code == 'O') return PlayerMark.o;
    return null;
  }
}

enum GameMode {
  pvp('pvp'),
  pvc('pvc');

  const GameMode(this.code);
  final String code;

  static GameMode fromCode(String? code) =>
      code == 'pvp' ? GameMode.pvp : GameMode.pvc;
}

enum Difficulty {
  easy('easy'),
  medium('medium'),
  hard('hard');

  const Difficulty(this.code);
  final String code;

  static Difficulty fromCode(String? code) {
    for (final d in values) {
      if (d.code == code) return d;
    }
    return Difficulty.hard;
  }
}

enum StarterMode {
  x('X'),
  o('O'),
  alternate('alternate');

  const StarterMode(this.code);
  final String code;

  static StarterMode fromCode(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return StarterMode.alternate;
  }
}

enum BotPersona {
  friendly('friendly'),
  witty('witty'),
  sassy('sassy');

  const BotPersona(this.code);
  final String code;

  static BotPersona fromCode(String? code) {
    for (final p in values) {
      if (p.code == code) return p;
    }
    return BotPersona.witty;
  }
}

enum BotLanguage {
  en('en'),
  bn('bn');

  const BotLanguage(this.code);
  final String code;

  static BotLanguage fromCode(String? code) =>
      code == 'en' ? BotLanguage.en : BotLanguage.bn;
}

enum HistoryFilter { all, x, o, draw }

class DifficultyInfo {
  const DifficultyInfo({
    required this.id,
    required this.label,
    required this.tagline,
    required this.description,
  });

  final Difficulty id;
  final String label;
  final String tagline;
  final String description;
}

class PersonaInfo {
  const PersonaInfo({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.labelEn,
    required this.labelBn,
    required this.taglineEn,
    required this.taglineBn,
    required this.greetingEn,
    required this.greetingBn,
  });

  final BotPersona id;
  final String nameEn;
  final String nameBn;
  final String labelEn;
  final String labelBn;
  final String taglineEn;
  final String taglineBn;
  final String greetingEn;
  final String greetingBn;

  String name(BotLanguage lang) => lang == BotLanguage.bn ? nameBn : nameEn;
  String label(BotLanguage lang) => lang == BotLanguage.bn ? labelBn : labelEn;
  String tagline(BotLanguage lang) =>
      lang == BotLanguage.bn ? taglineBn : taglineEn;
  String greeting(BotLanguage lang) =>
      lang == BotLanguage.bn ? greetingBn : greetingEn;
}

class QuickPrompt {
  const QuickPrompt({
    required this.id,
    required this.label,
    required this.text,
  });

  final String id;
  final String label;
  final String text;
}

class AppSettings {
  const AppSettings({
    this.playerXName = 'Player X',
    this.playerOName = 'Player O',
    this.mode = GameMode.pvc,
    this.difficulty = Difficulty.hard,
    this.starterMode = StarterMode.alternate,
    this.soundEnabled = true,
    this.soundVolume = 0.65,
    this.confettiEnabled = true,
    this.animationsEnabled = true,
    this.isDarkMode = false,
    this.chatbotEnabled = true,
    this.botAutoReact = true,
    this.botPersona = BotPersona.witty,
    this.botLanguage = BotLanguage.bn,
  });

  final String playerXName;
  final String playerOName;
  final GameMode mode;
  final Difficulty difficulty;
  final StarterMode starterMode;
  final bool soundEnabled;
  final double soundVolume;
  final bool confettiEnabled;
  final bool animationsEnabled;
  final bool isDarkMode;
  final bool chatbotEnabled;
  final bool botAutoReact;
  final BotPersona botPersona;
  final BotLanguage botLanguage;

  AppSettings copyWith({
    String? playerXName,
    String? playerOName,
    GameMode? mode,
    Difficulty? difficulty,
    StarterMode? starterMode,
    bool? soundEnabled,
    double? soundVolume,
    bool? confettiEnabled,
    bool? animationsEnabled,
    bool? isDarkMode,
    bool? chatbotEnabled,
    bool? botAutoReact,
    BotPersona? botPersona,
    BotLanguage? botLanguage,
  }) {
    return AppSettings(
      playerXName: playerXName ?? this.playerXName,
      playerOName: playerOName ?? this.playerOName,
      mode: mode ?? this.mode,
      difficulty: difficulty ?? this.difficulty,
      starterMode: starterMode ?? this.starterMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
      confettiEnabled: confettiEnabled ?? this.confettiEnabled,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      chatbotEnabled: chatbotEnabled ?? this.chatbotEnabled,
      botAutoReact: botAutoReact ?? this.botAutoReact,
      botPersona: botPersona ?? this.botPersona,
      botLanguage: botLanguage ?? this.botLanguage,
    );
  }

  Map<String, dynamic> toJson() => {
        'playerXName': playerXName,
        'playerOName': playerOName,
        'mode': mode.code,
        'difficulty': difficulty.code,
        'starterMode': starterMode.code,
        'soundEnabled': soundEnabled,
        'soundVolume': soundVolume,
        'confettiEnabled': confettiEnabled,
        'animationsEnabled': animationsEnabled,
        'theme': isDarkMode ? 'dark' : 'light',
        'chatbotEnabled': chatbotEnabled,
        'botAutoReact': botAutoReact,
        'botPersona': botPersona.code,
        'botLanguage': botLanguage.code,
      };

  static AppSettings fromJson(Map<String, dynamic> json) {
    final vol = json['soundVolume'];
    final safeVol = vol is num && vol.isFinite
        ? vol.toDouble().clamp(0.0, 1.0)
        : 0.65;
    return AppSettings(
      playerXName: sanitizePlayerName(json['playerXName'], 'Player X'),
      playerOName: sanitizePlayerName(json['playerOName'], 'Player O'),
      mode: GameMode.fromCode(json['mode'] as String?),
      difficulty: Difficulty.fromCode(json['difficulty'] as String?),
      starterMode: StarterMode.fromCode(json['starterMode'] as String?),
      soundEnabled: json['soundEnabled'] is bool
          ? json['soundEnabled'] as bool
          : true,
      soundVolume: safeVol,
      confettiEnabled: json['confettiEnabled'] is bool
          ? json['confettiEnabled'] as bool
          : true,
      animationsEnabled: json['animationsEnabled'] is bool
          ? json['animationsEnabled'] as bool
          : true,
      isDarkMode: json['theme'] == 'dark',
      chatbotEnabled: json['chatbotEnabled'] is bool
          ? json['chatbotEnabled'] as bool
          : true,
      botAutoReact: json['botAutoReact'] is bool
          ? json['botAutoReact'] as bool
          : true,
      botPersona: BotPersona.fromCode(json['botPersona'] as String?),
      botLanguage: BotLanguage.fromCode(json['botLanguage'] as String?),
    );
  }
}

class ScoreState {
  const ScoreState({
    this.xWins = 0,
    this.oWins = 0,
    this.draws = 0,
    this.streakWinner,
    this.streakCount = 0,
  });

  final int xWins;
  final int oWins;
  final int draws;
  final PlayerMark? streakWinner;
  final int streakCount;

  int get totalGames => xWins + oWins + draws;

  Map<String, dynamic> toJson() => {
        'xWins': xWins,
        'oWins': oWins,
        'draws': draws,
        'currentStreak': {
          'winner': streakWinner?.code,
          'count': streakCount,
        },
      };

  static ScoreState fromJson(Map<String, dynamic> json) {
    final streak = json['currentStreak'];
    PlayerMark? winner;
    int count = 0;
    if (streak is Map) {
      winner = PlayerMark.fromCode(streak['winner'] as String?);
      final c = streak['count'];
      if (c is int && c >= 0) count = c;
    }
    int safeInt(dynamic v) => v is int && v >= 0 ? v : 0;
    return ScoreState(
      xWins: safeInt(json['xWins']),
      oWins: safeInt(json['oWins']),
      draws: safeInt(json['draws']),
      streakWinner: winner,
      streakCount: count,
    );
  }
}

class GameEvaluation {
  const GameEvaluation({
    required this.winner,
    required this.line,
    required this.isDraw,
    required this.isTerminal,
  });

  final PlayerMark? winner;
  final List<int>? line;
  final bool isDraw;
  final bool isTerminal;

  static const ongoing = GameEvaluation(
    winner: null,
    line: null,
    isDraw: false,
    isTerminal: false,
  );
}

class MatchRecord {
  const MatchRecord({
    required this.id,
    required this.timestamp,
    required this.board,
    required this.winner,
    required this.isDraw,
    required this.mode,
    required this.difficulty,
    required this.playerXName,
    required this.playerOName,
    required this.moveCount,
    required this.durationMs,
  });

  final String id;
  final int timestamp;
  final List<PlayerMark?> board;
  final PlayerMark? winner;
  final bool isDraw;
  final GameMode mode;
  final Difficulty difficulty;
  final String playerXName;
  final String playerOName;
  final int moveCount;
  final int durationMs;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp,
        'board': board.map((e) => e?.code).toList(),
        'winner': winner?.code,
        'isDraw': isDraw,
        'mode': mode.code,
        'difficulty': difficulty.code,
        'playerXName': playerXName,
        'playerOName': playerOName,
        'moveCount': moveCount,
        'durationMs': durationMs,
      };

  static MatchRecord? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final boardRaw = raw['board'];
    if (id is! String || boardRaw is! List || boardRaw.length != 9) {
      return null;
    }
    return MatchRecord(
      id: id,
      timestamp: raw['timestamp'] is int
          ? raw['timestamp'] as int
          : DateTime.now().millisecondsSinceEpoch,
      board: boardRaw.map((e) => PlayerMark.fromCode(e as String?)).toList(),
      winner: PlayerMark.fromCode(raw['winner'] as String?),
      isDraw: raw['isDraw'] == true,
      mode: GameMode.fromCode(raw['mode'] as String?),
      difficulty: Difficulty.fromCode(raw['difficulty'] as String?),
      playerXName: raw['playerXName'] is String
          ? raw['playerXName'] as String
          : 'Player X',
      playerOName: raw['playerOName'] is String
          ? raw['playerOName'] as String
          : 'Player O',
      moveCount: raw['moveCount'] is int ? raw['moveCount'] as int : 0,
      durationMs: raw['durationMs'] is int ? raw['durationMs'] as int : 0,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.botName,
    this.hintIndex,
  });

  final String id;
  final String sender; // 'bot' or 'user'
  final String text;
  final int timestamp;
  final String? botName;
  final int? hintIndex;

  bool get isUser => sender == 'user';
  bool get isBot => sender == 'bot';

  Map<String, dynamic> toJson() => {
        'id': id,
        'sender': sender,
        'text': text,
        'timestamp': timestamp,
        if (botName != null) 'botName': botName,
        if (hintIndex != null) 'hintIndex': hintIndex,
      };

  static ChatMessage? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final sender = raw['sender'];
    final text = raw['text'];
    if (id is! String ||
        (sender != 'bot' && sender != 'user') ||
        text is! String) {
      return null;
    }
    return ChatMessage(
      id: id,
      sender: sender as String,
      text: text,
      timestamp: raw['timestamp'] is int
          ? raw['timestamp'] as int
          : DateTime.now().millisecondsSinceEpoch,
      botName: raw['botName'] as String?,
      hintIndex: raw['hintIndex'] is int ? raw['hintIndex'] as int : null,
    );
  }
}

class ArenaConstants {
  static const String aiBotName = 'AI Bot';
  static const int maxHistory = 50;
  static const int maxChatMessages = 40;

  static const String settingsKey = 'ox-arena:settings:v2';
  static const String scoresKey = 'ox-arena:scores:v1';
  static const String historyKey = 'ox-arena:history:v1';
  static const String chatKey = 'ox-arena:chat:v2';

  static const List<List<int>> winLines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  static const Map<Difficulty, DifficultyInfo> difficulties = {
    Difficulty.easy: DifficultyInfo(
      id: Difficulty.easy,
      label: 'Easy',
      tagline: 'Casual & forgiving',
      description: 'Random valid moves — great for warming up.',
    ),
    Difficulty.medium: DifficultyInfo(
      id: Difficulty.medium,
      label: 'Medium',
      tagline: 'Balanced tactics',
      description: 'Spots wins and blocks, yet leaves openings.',
    ),
    Difficulty.hard: DifficultyInfo(
      id: Difficulty.hard,
      label: 'Hard',
      tagline: 'Unbeatable Minimax',
      description: 'Evaluates every outcome. Draw is your best shot.',
    ),
  };

  static const Map<BotPersona, PersonaInfo> personas = {
    BotPersona.friendly: PersonaInfo(
      id: BotPersona.friendly,
      nameEn: 'Coach Nova',
      nameBn: 'কোচ নোভা',
      labelEn: 'Friendly',
      labelBn: 'বন্ধুত্বপূর্ণ',
      taglineEn: 'Upbeat tips & cheers',
      taglineBn: 'উৎসাহ আর দারুণ টিপস',
      greetingEn:
          "Hey there! I'm Coach Nova. Need a strategy hint, a quick joke, or someone to cheer your moves?",
      greetingBn:
          'হ্যালো! আমি কোচ নোভা। স্ট্র্যাটেজি হিন্ট, মজার জোক, নাকি চিয়ারআপ লাগবে?',
    ),
    BotPersona.witty: PersonaInfo(
      id: BotPersona.witty,
      nameEn: 'Quip Bot',
      nameBn: 'কুইপ বট',
      labelEn: 'Witty',
      labelBn: 'মজারু',
      taglineEn: 'Playful arcade banter',
      taglineBn: 'খুনসুটি আর মজার আড্ডা',
      greetingEn:
          'Welcome to OX Arena! Ask me for a hint, a terrible Tic Tac Toe pun, or try roasting me. No hard feelings!',
      greetingBn:
          'OX Arena-তে স্বাগতম! হিন্ট, মজার জোক, কয়েন টস, বা আমার সাথে রোস্ট যুদ্ধ করতে পারো!',
    ),
    BotPersona.sassy: PersonaInfo(
      id: BotPersona.sassy,
      nameEn: 'Boss Bot',
      nameBn: 'বস বট',
      labelEn: 'Sassy',
      labelBn: 'সাসি',
      taglineEn: 'Dramatic esports rival',
      taglineBn: 'কড়া চ্যালেঞ্জার মুড',
      greetingEn:
          "Oh, look who wandered into my grid. I'm Boss Bot. Dare ask for a hint, or are you feeling brave?",
      greetingBn:
          'বাহ, কে এসেছে আমার গ্রিডে! আমি বস বট। সাহস থাকলে হিন্ট চাও, না হলে নিজেই খেলে দেখাও!',
    ),
  };

  static const List<QuickPrompt> quickPromptsEn = [
    QuickPrompt(id: 'hint', label: 'Hint', text: 'Give me a hint!'),
    QuickPrompt(id: 'joke', label: 'Joke', text: 'Tell me a joke'),
    QuickPrompt(id: 'roast', label: 'Roast me', text: 'Roast my gameplay'),
    QuickPrompt(id: 'score', label: 'Score', text: "What's the score?"),
    QuickPrompt(id: 'coin', label: 'Flip coin', text: 'Flip a coin'),
    QuickPrompt(id: 'rps', label: 'Play RPS', text: 'Rock paper scissors!'),
  ];

  static const List<QuickPrompt> quickPromptsBn = [
    QuickPrompt(id: 'hint', label: 'হিন্ট', text: 'হিন্ট দাও!'),
    QuickPrompt(id: 'joke', label: 'জোক', text: 'একটা জোক বলো'),
    QuickPrompt(id: 'roast', label: 'রোস্ট', text: 'আমাকে রোস্ট করো'),
    QuickPrompt(id: 'score', label: 'স্কোর', text: 'স্কোর কত?'),
    QuickPrompt(id: 'coin', label: 'টস করো', text: 'কয়েন ফ্লিপ করো'),
    QuickPrompt(id: 'rps', label: 'পাথর-কাগজ', text: 'পাথর কাগজ কাঁচি খেলো!'),
  ];
}

String sanitizePlayerName(dynamic raw, String fallback) {
  if (raw is! String) return fallback;
  final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (cleaned.isEmpty) return fallback;
  return cleaned.length > 16 ? cleaned.substring(0, 16) : cleaned;
}

String formatDurationMs(int ms) {
  if (ms < 0) return '0s';
  final totalSeconds = (ms / 1000).round().clamp(1, 999999);
  if (totalSeconds < 60) return '${totalSeconds}s';
  final mins = totalSeconds ~/ 60;
  final secs = totalSeconds % 60;
  return '${mins}m ${secs.toString().padLeft(2, '0')}s';
}

String formatClockTime(int timestampMs) {
  final dt = DateTime.fromMillisecondsSinceEpoch(timestampMs);
  final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final m = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '$h:$m $period';
}

Map<String, dynamic>? tryDecodeJsonMap(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  }
}

List<dynamic>? tryDecodeJsonList(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    return decoded is List ? decoded : null;
  } catch (_) {
    return null;
  }
}
