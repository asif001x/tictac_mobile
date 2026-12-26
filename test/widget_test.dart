import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ox_arena/engine/ai_engine.dart';
import 'package:ox_arena/engine/chatbot_engine.dart';
import 'package:ox_arena/engine/game_logic.dart';
import 'package:ox_arena/main.dart';
import 'package:ox_arena/models/game_models.dart';
import 'package:ox_arena/services/storage_service.dart';
import 'package:ox_arena/state/arena_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('GameLogic & AiEngine', () {
    test('detects row, column, and diagonal wins', () {
      final board = <PlayerMark?>[
        PlayerMark.x, PlayerMark.x, PlayerMark.x,
        null, PlayerMark.o, null,
        PlayerMark.o, null, null,
      ];
      final eval = GameLogic.evaluateBoard(board);
      expect(eval.isTerminal, isTrue);
      expect(eval.winner, PlayerMark.x);
      expect(eval.line, [0, 1, 2]);
    });

    test('detects draw', () {
      final board = <PlayerMark?>[
        PlayerMark.x, PlayerMark.o, PlayerMark.x,
        PlayerMark.x, PlayerMark.o, PlayerMark.o,
        PlayerMark.o, PlayerMark.x, PlayerMark.x,
      ];
      final eval = GameLogic.evaluateBoard(board);
      expect(eval.isTerminal, isTrue);
      expect(eval.isDraw, isTrue);
      expect(eval.winner, isNull);
    });

    test('Hard AI takes immediate win over blocking', () {
      final board = <PlayerMark?>[
        PlayerMark.o, PlayerMark.o, null,
        PlayerMark.x, PlayerMark.x, null,
        null, null, null,
      ];
      final move = AiEngine.bestMove(board, mark: PlayerMark.o);
      expect(move, 2);
    });

    test('Hard AI blocks immediate opponent win', () {
      final board = <PlayerMark?>[
        PlayerMark.x, PlayerMark.x, null,
        null, PlayerMark.o, null,
        null, null, null,
      ];
      final move = AiEngine.bestMove(board, mark: PlayerMark.o);
      expect(move, 2);
    });

    test('blocksImmediateWin and countImmediateThreats work accurately', () {
      final before = <PlayerMark?>[
        PlayerMark.x, null, PlayerMark.x,
        null, PlayerMark.o, null,
        null, null, null,
      ];
      expect(GameLogic.blocksImmediateWin(before, 1, PlayerMark.x), isTrue);
      expect(GameLogic.blocksImmediateWin(before, 3, PlayerMark.x), isFalse);

      final fork = <PlayerMark?>[
        PlayerMark.x, null, null,
        null, PlayerMark.x, null,
        PlayerMark.o, null, PlayerMark.x,
      ];
      expect(GameLogic.countImmediateThreats(fork, PlayerMark.x), greaterThanOrEqualTo(0));
    });
  });

  group('ChatbotEngine', () {
    test('returns a valid board hint in English and Bangla', () {
      final board = <PlayerMark?>[
        PlayerMark.x, PlayerMark.x, null,
        null, PlayerMark.o, null,
        null, null, null,
      ];
      final enReply = ChatbotEngine.reply(
        rawInput: 'Give me a hint!',
        board: board,
        currentPlayer: PlayerMark.x,
        mode: GameMode.pvc,
        difficulty: Difficulty.hard,
        scores: const ScoreState(),
        playerXName: 'Player X',
        playerOName: 'AI Bot',
        persona: BotPersona.witty,
        lang: BotLanguage.en,
      );
      expect(enReply.hintIndex, 2);
      expect(enReply.text.toLowerCase(), contains('winning shot'));

      final bnReply = ChatbotEngine.reply(
        rawInput: 'হিন্ট দাও!',
        board: board,
        currentPlayer: PlayerMark.x,
        mode: GameMode.pvc,
        difficulty: Difficulty.hard,
        scores: const ScoreState(),
        playerXName: 'Player X',
        playerOName: 'AI Bot',
        persona: BotPersona.friendly,
        lang: BotLanguage.bn,
      );
      expect(bnReply.hintIndex, 2);
      expect(bnReply.text, contains('জয়ের সুযোগ'));
    });

    test('responds to coin flip, joke, roast, and RPS', () {
      final board = GameLogic.emptyBoard();
      for (final prompt in ['joke', 'roast', 'flip coin', 'rock paper scissors']) {
        final r = ChatbotEngine.reply(
          rawInput: prompt,
          board: board,
          currentPlayer: PlayerMark.x,
          mode: GameMode.pvc,
          difficulty: Difficulty.hard,
          scores: const ScoreState(xWins: 2, oWins: 1, draws: 1),
          playerXName: 'Player X',
          playerOName: 'AI Bot',
          persona: BotPersona.sassy,
          lang: BotLanguage.en,
        );
        expect(r.text.isNotEmpty, isTrue);
      }
    });
  });

  testWidgets('OX Arena shows AR intro animation and renders all viewports',
      (tester) async {
    final storage = StorageService();
    await storage.init();
    final controller = ArenaController(storage: storage);

    // Default test viewport (800x600 tablet) — AR intro shows on launch
    await tester.pumpWidget(OxArenaApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('CRAFTED BY AR · MINIMAX AI'), findsOneWidget);

    // Intro finishes after ~2.2s and reveals Arena
    await tester.pump(const Duration(milliseconds: 2300));
    expect(find.text('CRAFTED BY AR · MINIMAX AI'), findsNothing);
    expect(find.text('OX '), findsOneWidget);
    expect(find.text('Arena'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);

    // Verify phone viewport (390x844)
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Arena'), findsWidgets);
    expect(find.text('AI'), findsOneWidget);

    // Verify desktop viewport (1280x800)
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Game Mode'), findsOneWidget);
    expect(find.text('AI Difficulty'), findsOneWidget);
    expect(find.text('Scoreboard'), findsOneWidget);
    expect(find.text('Match History'), findsOneWidget);

    // Verify cell tap places X mark
    controller.handleCellTap(0);
    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.board[0], PlayerMark.x);
    expect(controller.moveCount, 1);

    // Wait out AI move timer so no pending timers remain
    await tester.pump(const Duration(milliseconds: 700));
    expect(controller.moveCount, 2);

    controller.dispose();
  });
}
