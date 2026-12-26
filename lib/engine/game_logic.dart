import '../models/game_models.dart';

class GameLogic {
  static List<PlayerMark?> emptyBoard() => List<PlayerMark?>.filled(9, null);

  static List<int> availableMoves(List<PlayerMark?> board) {
    final moves = <int>[];
    for (var i = 0; i < board.length; i++) {
      if (board[i] == null) moves.add(i);
    }
    return moves;
  }

  static int moveCount(List<PlayerMark?> board) {
    var count = 0;
    for (final cell in board) {
      if (cell != null) count++;
    }
    return count;
  }

  static GameEvaluation evaluateBoard(List<PlayerMark?> board) {
    for (final line in ArenaConstants.winLines) {
      final first = board[line[0]];
      if (first != null && first == board[line[1]] && first == board[line[2]]) {
        return GameEvaluation(
          winner: first,
          line: line,
          isDraw: false,
          isTerminal: true,
        );
      }
    }
    final isFull = board.every((cell) => cell != null);
    return GameEvaluation(
      winner: null,
      line: null,
      isDraw: isFull,
      isTerminal: isFull,
    );
  }

  /// Returns an immediate winning move index for [mark], or null if none exists.
  static int? findImmediateWin(List<PlayerMark?> board, PlayerMark mark) {
    for (var i = 0; i < board.length; i++) {
      if (board[i] != null) continue;
      board[i] = mark;
      final won = evaluateBoard(board).winner == mark;
      board[i] = null;
      if (won) return i;
    }
    return null;
  }

  /// Returns true if placing [player] at [index] blocks an immediate win by [player].
  static bool blocksImmediateWin(
    List<PlayerMark?> boardBefore,
    int index,
    PlayerMark opponent,
  ) {
    final copy = List<PlayerMark?>.from(boardBefore);
    if (copy[index] != null) return false;
    copy[index] = opponent;
    return evaluateBoard(copy).winner == opponent;
  }

  /// Counts how many immediate winning moves [mark] has on [board].
  static int countImmediateThreats(List<PlayerMark?> board, PlayerMark mark) {
    var threats = 0;
    final copy = List<PlayerMark?>.from(board);
    for (var i = 0; i < 9; i++) {
      if (copy[i] != null) continue;
      copy[i] = mark;
      if (evaluateBoard(copy).winner == mark) threats++;
      copy[i] = null;
    }
    return threats;
  }

  static const List<String> _bnDigits = [
    '০',
    '১',
    '২',
    '৩',
    '৪',
    '৫',
    '৬',
    '৭',
    '৮',
    '৯',
  ];

  static String toBanglaDigits(Object value) {
    return value.toString().replaceAllMapped(
          RegExp(r'\d'),
          (m) => _bnDigits[int.parse(m.group(0)!)],
        );
  }

  static String cellLabel(int index, BotLanguage lang) {
    final row = index ~/ 3 + 1;
    final col = index % 3 + 1;
    if (lang == BotLanguage.bn) {
      return 'সারি ${toBanglaDigits(row)}, কলাম ${toBanglaDigits(col)}';
    }
    return 'Row $row, Column $col';
  }

  static String cellZone(int index, BotLanguage lang) {
    final isCenter = index == 4;
    final isCorner = index == 0 || index == 2 || index == 6 || index == 8;
    if (lang == BotLanguage.bn) {
      return isCenter ? 'মাঝখান' : (isCorner ? 'কোণা' : 'ধার');
    }
    return isCenter ? 'center' : (isCorner ? 'corner' : 'edge');
  }
}
