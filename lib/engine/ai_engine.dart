import 'dart:math';

import '../models/game_models.dart';
import 'game_logic.dart';

class AiEngine {
  static final Random _random = Random();

  /// Move evaluation ordering favors center, corners, then edges.
  static const List<int> _moveOrder = [4, 0, 2, 6, 8, 1, 3, 5, 7];

  static int _pickRandom(List<int> list) =>
      list[_random.nextInt(list.length)];

  static int _minimax(
    List<PlayerMark?> board,
    int depth,
    bool isMaximizing,
    PlayerMark aiMark,
    int alpha,
    int beta,
  ) {
    final eval = GameLogic.evaluateBoard(board);
    if (eval.isTerminal) {
      if (eval.winner == aiMark) return 10 - depth;
      if (eval.winner != null) return depth - 10;
      return 0;
    }

    final actor = isMaximizing ? aiMark : aiMark.opponent;
    if (isMaximizing) {
      var best = -1000;
      for (final idx in _moveOrder) {
        if (board[idx] != null) continue;
        board[idx] = actor;
        final score = _minimax(board, depth + 1, false, aiMark, alpha, beta);
        board[idx] = null;
        if (score > best) best = score;
        if (best > alpha) alpha = best;
        if (beta <= alpha) break;
      }
      return best;
    } else {
      var best = 1000;
      for (final idx in _moveOrder) {
        if (board[idx] != null) continue;
        board[idx] = actor;
        final score = _minimax(board, depth + 1, true, aiMark, alpha, beta);
        board[idx] = null;
        if (score < best) best = score;
        if (best < beta) beta = best;
        if (beta <= alpha) break;
      }
      return best;
    }
  }

  /// Computes the mathematically optimal move index using alpha-beta Minimax.
  static int bestMove(List<PlayerMark?> board, {PlayerMark mark = PlayerMark.o}) {
    final copy = List<PlayerMark?>.from(board);
    final moves = GameLogic.availableMoves(copy);
    if (moves.isEmpty) return -1;
    if (moves.length == 9) return 4;

    var bestScore = -1000;
    var chosen = moves.first;
    for (final idx in _moveOrder) {
      if (copy[idx] != null) continue;
      copy[idx] = mark;
      final score = _minimax(copy, 0, false, mark, -1000, 1000);
      copy[idx] = null;
      if (score > bestScore) {
        bestScore = score;
        chosen = idx;
      }
    }
    return chosen;
  }

  /// Chooses a move based on selected difficulty.
  static int chooseMove(
    List<PlayerMark?> board, {
    Difficulty difficulty = Difficulty.hard,
    PlayerMark aiMark = PlayerMark.o,
  }) {
    if (GameLogic.evaluateBoard(board).isTerminal) return -1;
    final moves = GameLogic.availableMoves(board);
    if (moves.isEmpty) return -1;

    switch (difficulty) {
      case Difficulty.easy:
        return _pickRandom(moves);
      case Difficulty.medium:
        final copy = List<PlayerMark?>.from(board);
        final winMove = GameLogic.findImmediateWin(copy, aiMark);
        if (winMove != null && _random.nextDouble() < 0.75) {
          return winMove;
        }
        final blockMove = GameLogic.findImmediateWin(copy, aiMark.opponent);
        if (blockMove != null && _random.nextDouble() < 0.70) {
          return blockMove;
        }
        if (_random.nextDouble() < 0.50) {
          return bestMove(copy, mark: aiMark);
        }
        return _pickRandom(moves);
      case Difficulty.hard:
        return bestMove(board, mark: aiMark);
    }
  }
}
