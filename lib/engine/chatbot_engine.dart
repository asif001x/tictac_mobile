import 'dart:math';

import '../models/game_models.dart';
import 'ai_engine.dart';
import 'game_logic.dart';

class ChatbotReply {
  const ChatbotReply({required this.text, this.hintIndex});
  final String text;
  final int? hintIndex;
}

class ChatbotEngine {
  static final Random _random = Random();
  static final Map<String, String> _lastPick = {};

  static String _pickNonRepeating(String key, List<String> pool) {
    if (pool.isEmpty) return '';
    if (pool.length == 1) return pool.first;
    final prev = _lastPick[key];
    final candidates = pool.where((item) => item != prev).toList();
    final choice = candidates[_random.nextInt(candidates.length)];
    _lastPick[key] = choice;
    return choice;
  }

  static const _jokesEn = [
    'Why did the X break up with the O? Because there was no diagonal spark — only mixed signals!',
    'How does a Tic Tac Toe pro stay cool? They always hang out near the corners… great draft!',
    'My doctor told me I play too much Tic Tac Toe. I said, "Okay, draw me a prescription."',
    'Why is Minimax terrible at parties? It already calculated every possible conversation ending in a draw.',
    'I tried inventing 1×1 Tic Tac Toe once. Honestly, the first player was way too OP.',
    'What do you call three Os in a row during a bakery heist? A donut conspiracy!',
    'Parallel lines have so much in common… too bad they never win a game of Tic Tac Toe.',
    'Why did the AI refuse to pick an edge square? It had trust issues with people who live on the edge.',
  ];

  static const _jokesBn = [
    'X আর O-এর ব্রেকআপ কেন হলো জানো? কারণ ওদের মাঝে কোনো ডায়াগোনাল স্পার্ক ছিল না — শুধুই মিক্সড সিগন্যাল!',
    'টিক-ট্যাক-টো প্রো প্লেয়াররা সবসময় ঠান্ডা মাথায় থাকে কেন? কারণ ওরা কোণায় বসে বাতাস খায়!',
    'ডাক্তার বলল, "তুমি এত টিক-ট্যাক-টো খেলো কেন?" আমি বললাম, "আচ্ছা ঠিক আছে, একটা ড্র-ইং প্রেসক্রিপশন দাও!"',
    'মিনিম্যাক্স অ্যালগরিদমকে পার্টিতে ডাকে না কেন? কারণ ও আগেই হিসাব করে ফেলে সব আড্ডাই ড্র হবে!',
    'একবার ১×১ টিক-ট্যাক-টো বানাতে গিয়েছিলাম — প্রথম প্লেয়ারটাকে দেখে মনে হলো চিটকোড মেরে দিয়েছে!',
    'পরপর তিনটা O পেলে কী হয় জানো? বেকারির ডোনাট গ্যাং!',
    'সমান্তরাল লাইনের মধ্যে অনেক মিল… শুধু দুঃখের বিষয় ওরা জীবনেও টিক-ট্যাক-টো জিততে পারে না!',
  ];

  static const _factsEn = [
    'Fun fact: There are 255,168 possible legal Tic Tac Toe games — and only 138 unique terminal board shapes up to symmetry!',
    'Trivia: Versions of three-in-a-row (Terni Lapilli) were carved into Roman pavement over 2,000 years ago.',
    'Math nugget: With perfect play from both sides, Tic Tac Toe ALWAYS ends in a draw — our Hard AI runs full alpha-beta Minimax to prove it.',
    'Strategy tip: The center square sits on 4 winning lines, each corner sits on 3, and each edge only touches 2!',
  ];

  static const _factsBn = [
    'মজার তথ্য: টিক-ট্যাক-টো-তে মোট ২,৫৫,১৬৮ রকমের বৈধ খেলা সম্ভব — আর সিমেট্রি বাদ দিলে শেষ বোর্ডের ধরন মাত্র ১৩৮টি!',
    'ইতিহাস: প্রায় ২,০০০ বছর আগে রোমানরা রাস্তার পাথরে খোদাই করে এই খেলার পুরোনো ভার্সন (Terni Lapilli) খেলত!',
    'গণিতের জাদু: দুজনই নিখুঁতভাবে খেললে টিক-ট্যাক-টো সবসময় ড্র হয় — আমাদের Hard AI আলফা-বিটা মিনিম্যাক্স দিয়ে সেটাই প্রমাণ করে!',
    'টিপস: মাঝখানের ঘরটা ৪টি জেতার লাইনে থাকে, কোণার ঘর ৩টি, আর ধারের ঘর মাত্র ২টি লাইনে!',
  ];

  static const Map<BotPersona, List<String>> _roastsEn = {
    BotPersona.friendly: [
      'Okay, tiny roast: you play with great vibes… and slightly chaotic corners. Still rooting for you!',
      'Your strategy is like a surprise birthday party — nobody knows what happens next, including you!',
      'I would roast you harder, but I respect anyone brave enough to face Minimax!',
    ],
    BotPersona.witty: [
      'Your opening moves have real "clicked while sneezing" energy. Respect the mystery.',
      'If overthinking were a diagonal, you would have won three matches ago.',
      'I ran your last move through Minimax and it literally sighed.',
      'Plot twist: you are my favorite sparring partner… mostly because my win rate loves you.',
    ],
    BotPersona.sassy: [
      'I have seen random number generators build cleaner forks than that.',
      'Honestly, your strategy is bold. Wrong, sure — but wonderfully bold.',
      'Even Easy Mode takes notes on how NOT to defend the center after watching that.',
      "Don't worry, losing to perfection is practically a participation trophy.",
    ],
  };

  static const Map<BotPersona, List<String>> _roastsBn = {
    BotPersona.friendly: [
      'হালকা রোস্ট করি: তোমার মুড দারুণ… শুধু কোণাগুলো একটু কনফিউজড! তবুও আমি তোমার দলেই!',
      'তোমার স্ট্র্যাটেজি যেন সারপ্রাইজ বার্থডে পার্টি — এরপর কী হবে তুমি নিজেও জানো না!',
      'আরও কড়া রোস্ট করতাম, কিন্তু মিনিম্যাক্সের সাথে খেলতে আসা সাহসী মানুষদের আমি সম্মান করি!',
    ],
    BotPersona.witty: [
      'তোমার ওপেনিং চাল দেখে মনে হচ্ছে হাঁচি দেওয়ার সময় ভুল করে ক্লিক পড়ে গেছে!',
      'অতিরিক্ত চিন্তা করা যদি ডায়াগোনাল হতো, তুমি তিন ম্যাচ আগেই জিতে যেতে!',
      'তোমার শেষ চালটা মিনিম্যাক্সে চেক করে দেখলাম — অ্যালগরিদমটা দীর্ঘশ্বাস ফেলেছে!',
      'সত্যি বলি: তুমি আমার ফেভারিট পার্টনার… কারণ তোমার জন্য আমার উইন-রেটটা দারুণ সুন্দর!',
    ],
    BotPersona.sassy: [
      'র‍্যান্ডম নম্বর জেনারেটরও এর চেয়ে ভালো ফর্ক বানায়!',
      'তোমার স্ট্র্যাটেজি বেশ সাহসী। ভুল অবশ্যই — কিন্তু দারুণ সাহসী!',
      'Easy Mode-ও তোমার ডিফেন্স দেখে নোট নিচ্ছে যে কীভাবে খেলতে হয় না!',
      'মন খারাপ করো না, পারফেকশনের কাছে হারাটাও একটা আর্ট!',
    ],
  };

  static String personaGreeting(BotPersona persona, BotLanguage lang) {
    final info = ArenaConstants.personas[persona]!;
    return info.greeting(lang);
  }

  static ChatbotReply _buildHint({
    required List<PlayerMark?> board,
    required PlayerMark currentPlayer,
    required GameMode mode,
    required BotPersona persona,
    required BotLanguage lang,
  }) {
    final eval = GameLogic.evaluateBoard(board);
    if (eval.isTerminal) {
      return ChatbotReply(
        text: lang == BotLanguage.bn
            ? 'এই রাউন্ডটা শেষ হয়ে গেছে! "New Game" চেপে নতুন রাউন্ড শুরু করো, তখন হিন্ট দেব।'
            : 'This round is over! Hit "New Game" to start a fresh match and I will scout the next move.',
      );
    }

    if (mode == GameMode.pvc && currentPlayer == PlayerMark.o) {
      return ChatbotReply(
        text: lang == BotLanguage.bn
            ? 'একটু দাঁড়াও, এখন AI Bot ভাবছে — পরের চালে হিন্ট দেব!'
            : "Hang on, it's the AI's turn right now — ask again once it's your move!",
      );
    }

    final idx = AiEngine.bestMove(board, mark: currentPlayer);
    if (idx < 0) {
      return ChatbotReply(
        text: lang == BotLanguage.bn
            ? 'কোনো ফাঁকা ঘর নেই!'
            : 'No empty squares left on the grid!',
      );
    }

    final label = GameLogic.cellLabel(idx, lang);
    final zone = GameLogic.cellZone(idx, lang);
    final isWin = GameLogic.findImmediateWin(
          List<PlayerMark?>.from(board),
          currentPlayer,
        ) ==
        idx;
    final isBlock =
        GameLogic.blocksImmediateWin(board, idx, currentPlayer.opponent);

    if (lang == BotLanguage.bn) {
      if (isWin) {
        return ChatbotReply(
          text: 'জয়ের সুযোগ! $label ($zone)-এ চাল দাও — এখনি ম্যাচ শেষ! বোর্ডে হাইলাইট করে দিলাম।',
          hintIndex: idx,
        );
      }
      if (isBlock) {
        return ChatbotReply(
          text: 'সাবধান! আগে $label ($zone)-এ ব্লক করো, না হলে বিপদ! ঘরটা হাইলাইট করে দিয়েছি।',
          hintIndex: idx,
        );
      }
      final prefix = switch (persona) {
        BotPersona.friendly => 'আমার টিপস:',
        BotPersona.witty => 'গোপন তথ্য ফাঁস:',
        BotPersona.sassy => 'শুধু এইবার বলছি:',
      };
      return ChatbotReply(
        text: '$prefix মিনিম্যাক্স অনুযায়ী সেরা চাল হলো $label ($zone)। বোর্ডে ঘরটা জ্বলছে!',
        hintIndex: idx,
      );
    }

    if (isWin) {
      return ChatbotReply(
        text: 'Winning shot! Play $label ($zone) right now to close out the round. Highlighted it for you!',
        hintIndex: idx,
      );
    }
    if (isBlock) {
      return ChatbotReply(
        text: 'Defense first! Block at $label ($zone) immediately before they take it. Lit it up on the grid!',
        hintIndex: idx,
      );
    }
    final prefix = switch (persona) {
      BotPersona.friendly => 'Best look:',
      BotPersona.witty => 'Minimax whispers:',
      BotPersona.sassy => 'Fine, take the cheat sheet:',
    };
    return ChatbotReply(
      text: '$prefix Try $label ($zone). I highlighted it right on the board for you!',
      hintIndex: idx,
    );
  }

  static ChatbotReply reply({
    required String rawInput,
    required List<PlayerMark?> board,
    required PlayerMark currentPlayer,
    required GameMode mode,
    required Difficulty difficulty,
    required ScoreState scores,
    required String playerXName,
    required String playerOName,
    required BotPersona persona,
    required BotLanguage lang,
  }) {
    final text = rawInput.trim().toLowerCase();
    if (text.isEmpty) {
      return ChatbotReply(
        text: lang == BotLanguage.bn
            ? 'কিছু একটা লিখো — হিন্ট, জোক, রোস্ট বা স্কোর!'
            : 'Say something — ask for a hint, a joke, a roast, or the score!',
      );
    }

    bool matches(List<String> keys) => keys.any((k) => text.contains(k));

    // Hint
    if (matches([
      'hint',
      'best move',
      'help me',
      'next move',
      'where should',
      'suggest',
      'tip',
      'হিন্ট',
      'টিপস',
      'কোথায়',
      'চাল',
      'বুদ্ধি',
      'সাজেশন',
    ])) {
      return _buildHint(
        board: board,
        currentPlayer: currentPlayer,
        mode: mode,
        persona: persona,
        lang: lang,
      );
    }

    // Score
    if (matches([
      'score',
      'standing',
      'stats',
      'win',
      'record',
      'streak',
      'স্কোর',
      'জিত',
      'হার',
      'হিসাব',
      'স্ট্যাট',
      'রেজাল্ট',
    ])) {
      final total = scores.totalGames;
      if (lang == BotLanguage.bn) {
        if (total == 0) {
          return const ChatbotReply(
            text: 'এখনো কোনো ম্যাচ শেষ হয়নি — বোর্ডে নেমে প্রথম জয়ের খাতা খোলো!',
          );
        }
        final streak = scores.streakWinner != null && scores.streakCount >= 2
            ? ' 🔥 ${scores.streakWinner == PlayerMark.x ? playerXName : playerOName} এখন ${GameLogic.toBanglaDigits(scores.streakCount)} ম্যাচের স্ট্রিকে!'
            : '';
        return ChatbotReply(
          text:
              'বর্তমান স্কোর: $playerXName ${GameLogic.toBanglaDigits(scores.xWins)} · ড্র ${GameLogic.toBanglaDigits(scores.draws)} · $playerOName ${GameLogic.toBanglaDigits(scores.oWins)} (মোট ${GameLogic.toBanglaDigits(total)} ম্যাচ)।$streak',
        );
      }
      if (total == 0) {
        return const ChatbotReply(
          text: 'No finished matches yet — claim the first square and put a point on the board!',
        );
      }
      final streak = scores.streakWinner != null && scores.streakCount >= 2
          ? ' 🔥 ${scores.streakWinner == PlayerMark.x ? playerXName : playerOName} is on a ${scores.streakCount}-game streak!'
          : '';
      return ChatbotReply(
        text:
            'Scoreboard: $playerXName ${scores.xWins} · Draws ${scores.draws} · $playerOName ${scores.oWins} ($total played).$streak',
      );
    }

    // Joke
    if (matches(['joke', 'pun', 'funny', 'laugh', 'জোক', 'হাসি', 'মজা', 'কৌতুক'])) {
      final pool = lang == BotLanguage.bn ? _jokesBn : _jokesEn;
      return ChatbotReply(text: _pickNonRepeating('joke-${lang.code}', pool));
    }

    // Roast
    if (matches(['roast', 'insult', 'burn', 'trash talk', 'রোস্ট', 'পচা', 'খোচা', 'বকা'])) {
      final map = lang == BotLanguage.bn ? _roastsBn : _roastsEn;
      return ChatbotReply(
        text: _pickNonRepeating(
          'roast-${lang.code}-${persona.code}',
          map[persona]!,
        ),
      );
    }

    // Coin flip
    if (matches(['coin', 'flip', 'toss', 'heads', 'tails', 'কয়েন', 'টস', 'হেড', 'টেল'])) {
      final heads = _random.nextBool();
      if (lang == BotLanguage.bn) {
        return ChatbotReply(
          text: heads
              ? '🪙 কয়েন ঘুরছে… পড়ল **হেড**! এবার $playerXName-এর ভাগ্য ভালো!'
              : '🪙 কয়েন ঘুরছে… পড়ল **টেল**! $playerOName-কে কে থামাবে!',
        );
      }
      return ChatbotReply(
        text: heads
            ? '🪙 Coin flipped… **Heads!** Looks like momentum favors $playerXName.'
            : '🪙 Coin flipped… **Tails!** Call it fate for $playerOName.',
      );
    }

    // Rock Paper Scissors
    if (matches([
      'rps',
      'rock',
      'paper',
      'scissors',
      'পাথর',
      'কাগজ',
      'কাঁচি',
    ])) {
      final optsEn = ['Rock 🪨', 'Paper 📄', 'Scissors ✂️'];
      final optsBn = ['পাথর 🪨', 'কাগজ 📄', 'কাঁচি ✂️'];
      final userPick = _random.nextInt(3);
      final botPick = _random.nextInt(3);
      final same = userPick == botPick;
      final userWon = (userPick - botPick + 3) % 3 == 1;
      if (lang == BotLanguage.bn) {
        final outcome = same
            ? 'ড্র! দুজনই একই জিনিস ভাবছি!'
            : (userWon ? 'তুমি জিতে গেছ! রি-ম্যাচ চাই!' : 'আমি জিতলাম! আরেকবার?');
        return ChatbotReply(
          text: 'তুমি: ${optsBn[userPick]} vs আমি: ${optsBn[botPick]} — $outcome',
        );
      }
      final outcome = same
          ? "It's a tie! Great minds think alike."
          : (userWon ? 'You win this round! Rematch?' : 'I take that one! Best of three?');
      return ChatbotReply(
        text: 'You: ${optsEn[userPick]} vs Me: ${optsEn[botPick]} — $outcome',
      );
    }

    // Trivia / facts
    if (matches(['fact', 'trivia', 'history', 'math', 'তথ্য', 'ইতিহাস', 'গণিত'])) {
      final pool = lang == BotLanguage.bn ? _factsBn : _factsEn;
      return ChatbotReply(text: _pickNonRepeating('fact-${lang.code}', pool));
    }

    // Rules / help
    if (matches(['rule', 'how to', 'help', 'strategy', 'নিয়ম', 'কিভাবে', 'হেল্প', 'সাহায্য'])) {
      if (lang == BotLanguage.bn) {
        return const ChatbotReply(
          text:
              'নিয়ম সহজ: পাশাপাশি, উপর-নিচ বা কোণাকুনি ৩টি চিহ্ন মেলালেই জিত! প্রো টিপস: মাঝখানের ঘর আর কোণাগুলো ধরো, আর জিততে না পারলে হিন্ট বাটনে চাপ দাও!',
        );
      }
      return const ChatbotReply(
        text:
            'Simple rules: line up 3 marks horizontally, vertically, or diagonally to win! Pro tip: control the center and corners, and hit "Hint" anytime to highlight the best Minimax move.',
      );
    }

    // Greeting
    if (matches(['hi', 'hello', 'hey', 'salam', 'assalamu', 'হাই', 'হ্যালো', 'সালাম', 'কেমন'])) {
      final info = ArenaConstants.personas[persona]!;
      return ChatbotReply(
        text: lang == BotLanguage.bn
            ? 'হাই! আমি ${info.nameBn}। আজকের ম্যাচটা জমে যাক — হিন্ট, জোক, রোস্ট বা টস লাগলে বলো!'
            : "Hey! I'm ${info.nameEn}. Ready to light up the grid — ask for a hint, a joke, a roast, or a coin flip!",
      );
    }

    // Identity
    if (matches(['who are you', 'your name', 'bot', 'তুমি কে', 'নাম কি', 'নাম কী'])) {
      final info = ArenaConstants.personas[persona]!;
      return ChatbotReply(
        text: lang == BotLanguage.bn
            ? 'আমি ${info.nameBn} (${info.taglineBn}) — তোমার OX Arena সঙ্গী! বাংলা ও ইংরেজি দুটোতেই আড্ডা দিই!'
            : "I'm ${info.nameEn} (${info.taglineEn}) — your OX Arena sidekick powered by Minimax analysis!",
      );
    }

    // Thanks
    if (matches(['thank', 'thanks', 'nice', 'awesome', 'good bot', 'ধন্যবাদ', 'দারুণ', 'সেরা', 'শাবাশ'])) {
      return ChatbotReply(
        text: lang == BotLanguage.bn
            ? 'একদম! তুমি খেলতে থাকো, আমি সাইডলাইনে চিয়ার করছি!'
            : 'Anytime! Keep lining up those threes — I am cheering from the sidelines!',
      );
    }

    // Fallback
    if (lang == BotLanguage.bn) {
      return ChatbotReply(
        text: _pickNonRepeating('fallback-bn-${persona.code}', [
          'দারুণ বলেছ! তবে আমার মাথা এখন টিক-ট্যাক-টো গ্রিডে আটকে আছে — "হিন্ট", "জোক", "রোস্ট", "স্কোর" বা "টস করো" বলে দেখো!',
          'হুম, ইন্টারেস্টিং! তার আগে বলো, পরের চালের জন্য একটা হিন্ট দেব নাকি একটা জোক শুনবে?',
          'আমার প্রসেসর ভাবছে… আচ্ছা, এর মাঝে একটা কয়েন টস বা পাথর-কাগজ-কাঁচি হয়ে যাক?',
        ]),
      );
    }
    return ChatbotReply(
      text: _pickNonRepeating('fallback-en-${persona.code}', [
        'I like your energy! Ask me for a "hint", "joke", "roast", "score", "flip coin", or "play RPS" anytime.',
        'Solid thought — meanwhile, want me to highlight the best Minimax move or drop a terrible pun?',
        'My circuits are intrigued. Should we settle it with a coin flip or focus on the board?',
      ]),
    );
  }

  static String? reactToMove({
    required List<PlayerMark?> boardBefore,
    required List<PlayerMark?> boardAfter,
    required int moveIndex,
    required PlayerMark actor,
    required GameMode mode,
    required BotPersona persona,
    required BotLanguage lang,
    required String playerXName,
    required String playerOName,
  }) {
    final opponent = actor.opponent;
    final isAiActor = mode == GameMode.pvc && actor == PlayerMark.o;
    final actorName = actor == PlayerMark.x ? playerXName : playerOName;
    final blocked = GameLogic.blocksImmediateWin(boardBefore, moveIndex, opponent);
    final threats = GameLogic.countImmediateThreats(boardAfter, actor);
    final moves = GameLogic.moveCount(boardAfter);

    if (blocked) {
      if (lang == BotLanguage.bn) {
        if (isAiActor) {
          return _pickNonRepeating('ai-block-bn-${persona.code}', switch (persona) {
            BotPersona.friendly => [
                'ভালো চেষ্টা, $playerXName! লাইনটা আটকাতেই হলো — দারুণ চাপ দিয়েছ!',
                'উফ, আরেকটু হলেই জিতে যেতে! ${GameLogic.cellLabel(moveIndex, lang)}-এ ব্লক করলাম।',
              ],
            BotPersona.witty => [
                'নাহ্! দূর থেকেই দেখে ফেলেছি! ব্লকড!',
                'চমৎকার ফাঁদ পেতেছিলে $playerXName, কিন্তু আমি মই নিয়ে এসেছি!',
              ],
            BotPersona.sassy => [
                'সত্যি ভেবেছিলে ওটা আমি দেখব না? কিউট। ব্লকড!',
                'ডিনাইড! আরও চালাক কোনো প্ল্যান নিয়ে এসো!',
              ],
          });
        }
        return _pickNonRepeating('human-block-bn-${persona.code}', switch (persona) {
          BotPersona.friendly => [
              'অসাধারণ ব্লক, $actorName! বাজপাখির মতো চোখ!',
              'দারুণ ডিফেন্স, $actorName — রাউন্ডটা বাঁচিয়ে দিলে!',
            ],
          BotPersona.witty => [
              'ওরে, $actorName-এর কড়া ডিফেন্স!',
              'দারুণ ব্লক! $actorName আজকে ফুল ফর্মে!',
            ],
          BotPersona.sassy => [
              'বেয়াদবি! $actorName সত্যিই আমার প্ল্যান বুঝে ফেলল!',
              'আচ্ছা ঠিক আছে, ভালোই আটকালে… বেশি ভাব নিও না কিন্তু!',
            ],
        });
      }

      if (isAiActor) {
        return _pickNonRepeating('ai-block-en-${persona.code}', switch (persona) {
          BotPersona.friendly => [
              'Nice try, $playerXName! Had to block that line — great pressure though!',
              'Ooh, almost got me! Blocked at ${GameLogic.cellLabel(moveIndex, lang)}.',
            ],
          BotPersona.witty => [
              'Nope! Saw that coming from a mile away. Blocked!',
              'Nice trap attempt, $playerXName — I brought a ladder.',
            ],
          BotPersona.sassy => [
              "Did you really think I'd miss that? Cute. Blocked!",
              'Denied! Better find a sneakier angle than that.',
            ],
        });
      }
      return _pickNonRepeating('human-block-en-${persona.code}', switch (persona) {
        BotPersona.friendly => [
            'Clutch block by $actorName! Eyes like a hawk!',
            'Awesome defense, $actorName — saved the round!',
          ],
        BotPersona.witty => [
            'Ooh, stone-cold denial from $actorName!',
            'Big block! $actorName came to play defense today.',
          ],
        BotPersona.sassy => [
            'Rude! $actorName actually noticed my threat.',
            "Okay, okay, decent block… don't let it go to your head.",
          ],
      });
    }

    if (threats >= 2) {
      if (lang == BotLanguage.bn) {
        return _pickNonRepeating('fork-bn-${persona.code}', [
          'ওয়াও — $actorName ডাবল থ্রেট ফর্ক বানিয়েছে! একদম প্রো লেভেলের চাল!',
          'দুই দিক থেকে ফাঁদ! $actorName আজকে আগুন ঝরাচ্ছে!',
        ]);
      }
      return _pickNonRepeating('fork-en-${persona.code}', [
        'WHOA — double-threat fork by $actorName! Grandmaster energy!',
        'Two winning lines at once! That fork is icy cold, $actorName!',
      ]);
    }

    if (moves == 1) {
      final zone = GameLogic.cellZone(moveIndex, lang);
      if (lang == BotLanguage.bn) {
        if (moveIndex == 4) {
          return 'মাঝখান নিয়ে ওপেনিং! একদম ক্ল্যাসিক স্মার্ট চাল, $actorName!';
        }
        return '$zone দিয়ে শুরু! দেখি এই রাউন্ড কোন দিকে মোড় নেয়!';
      }
      if (moveIndex == 4) {
        return 'Center opening! Classic high-percentage move, $actorName!';
      }
      return 'Opening on the $zone — bold start, $actorName!';
    }

    return null;
  }

  static String reactToRoundEnd({
    required GameEvaluation eval,
    required GameMode mode,
    required Difficulty difficulty,
    required BotPersona persona,
    required BotLanguage lang,
    required String playerXName,
    required String playerOName,
    required int streakCount,
  }) {
    if (eval.isDraw) {
      if (lang == BotLanguage.bn) {
        return _pickNonRepeating('draw-bn-${persona.code}', switch (persona) {
          BotPersona.friendly => [
              'ড্র! দুজনেরই দারুণ ডিফেন্স — আরেকটা রাউন্ড হয়ে যাক!',
              'সমান সমান লড়াই! মিনিম্যাক্সের সাথে ড্র মানেই বড় জয়!',
            ],
          BotPersona.witty => [
              'ড্র! আমরা দুজনই কি বেশি চালাক হয়ে গেছি?',
              'কেউ হারলো না, কেউ জিতলো না — আসল বিজয়ী আমাদের ব্রেইন!',
            ],
          BotPersona.sassy => [
              'ড্র? ঠিক আছে, সম্মানজনক ফলাফল… এইবার!',
              'বেঁচে গেলে! পরের রাউন্ডে এত সহজে ছাড়ছি না।',
            ],
        });
      }
      return _pickNonRepeating('draw-en-${persona.code}', switch (persona) {
        BotPersona.friendly => [
            'Draw! Rock-solid defense from both sides — run it back!',
            'Dead even! Holding strong against tough play is a win in my book.',
          ],
        BotPersona.witty => [
            'A draw! Clearly we are two chess grandmasters trapped in a 3×3 grid.',
            'No winners, no losers — just two impeccable defenders.',
          ],
        BotPersona.sassy => [
            'A draw? Fine, I will allow it… this time.',
            'You survived the grid. Ready for the rematch?',
          ],
      });
    }

    final winner = eval.winner!;
    final aiWon = mode == GameMode.pvc && winner == PlayerMark.o;
    final winnerName = winner == PlayerMark.x ? playerXName : playerOName;
    final streakEn = streakCount >= 2 ? ' ($streakCount-game streak!)' : '';
    final streakBn = streakCount >= 2
        ? ' (${GameLogic.toBanglaDigits(streakCount)} ম্যাচের স্ট্রিক!)'
        : '';

    if (lang == BotLanguage.bn) {
      if (aiWon) {
        return _pickNonRepeating('ai-win-bn-${persona.code}', switch (persona) {
          BotPersona.friendly => [
              'এই রাউন্ড আমি নিলাম$streakBn — রি-ম্যাচ দাও, তুমি পারবে!',
              'গুড গেম, $playerXName! আরেকটা রাউন্ডে ঘুরে দাঁড়াও!',
            ],
          BotPersona.witty => [
              'GG EZ… আরে না মজা করলাম! দারুণ খেলেছ $playerXName$streakBn!',
              'বোর্ডটা আমার দখলে$streakBn! বদলা নেওয়ার সময় এসেছে!',
            ],
          BotPersona.sassy => [
              'মিনিম্যাক্স জিতেছে — চমকপ্রদ কিছু না$streakBn। আরেকবার চেষ্টা করবে?',
              'গ্রিডটা আমার$streakBn! প্রমাণ করো ওটা শুধু ভাগ্য ছিল!',
            ],
        });
      }
      return _pickNonRepeating('p-win-bn-${persona.code}', switch (persona) {
        BotPersona.friendly => [
            '🎉 অভিনন্দন $winnerName$streakBn! অসাধারণ খেলেছ!',
            'বাহ! দারুণ জয় $winnerName$streakBn — একদম চ্যাম্পিয়ন ভাইব!',
          ],
        BotPersona.witty => [
            'ওরে বাবা! $winnerName তো বোর্ড উড়িয়ে দিয়েছে$streakBn!',
            'স্যালুট $winnerName$streakBn! AI-এর সার্কিট গরম হয়ে গেছে!',
          ],
        BotPersona.sassy => [
            'ঠিক আছে মানলাম… $winnerName এইবার জিতলে$streakBn। পরেরটা আমার!',
            'ভালো চাল ছিল $winnerName$streakBn — বেশি খুশি হয়ো না কিন্তু!',
          ],
      });
    }

    if (aiWon) {
      return _pickNonRepeating('ai-win-en-${persona.code}', switch (persona) {
        BotPersona.friendly => [
            'I grabbed that round$streakEn — rematch and bounce right back!',
            'Good game, $playerXName! You had great ideas out there.',
          ],
        BotPersona.witty => [
            'GG! The grid sends its regards$streakEn. Ready for revenge?',
            'Beep boop, victory achieved$streakEn! Shake it off and go again.',
          ],
        BotPersona.sassy => [
            'Minimax sends its compliments$streakEn. Dare run that back?',
            'My grid, my trophy$streakEn. Prove me wrong next round.',
          ],
      });
    }

    return _pickNonRepeating('p-win-en-${persona.code}', switch (persona) {
      BotPersona.friendly => [
          '🎉 Huge win, $winnerName$streakEn! You crushed that line!',
          'Bravo, $winnerName$streakEn! Clean play from start to finish!',
        ],
      BotPersona.witty => [
          'Whoa! $winnerName just turned the grid into highlight reels$streakEn!',
          'Take a bow, $winnerName$streakEn — my circuits are slightly jealous!',
        ],
      BotPersona.sassy => [
          'Okay, fine… $winnerName earned that one$streakEn. Rematch immediately.',
          'Lucky diagonal? Maybe. Good win anyway, $winnerName$streakEn!',
        ],
    });
  }
}
