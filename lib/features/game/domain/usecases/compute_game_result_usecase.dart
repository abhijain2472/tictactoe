import '../entities/game.dart';

class ComputeGameResultUseCase {
  static const _wins = <List<int>>[
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  GameResult call(List<CellValue> board) {
    for (final line in _wins) {
      final a = board[line[0]];
      if (a == CellValue.empty) {
        continue;
      }
      if (a == board[line[1]] && a == board[line[2]]) {
        return a == CellValue.x ? GameResult.xWins : GameResult.oWins;
      }
    }

    return board.any((c) => c == CellValue.empty)
        ? GameResult.none
        : GameResult.draw;
  }
}
