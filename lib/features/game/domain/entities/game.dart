import 'package:equatable/equatable.dart';

enum CellValue { empty, x, o }

enum GameStatus { waiting, playing, finished }

enum GameResult { none, xWins, oWins, draw }

class Game extends Equatable {
  final String id;
  final List<CellValue> board;
  final String currentTurnUid;
  final GameStatus status;
  final GameResult result;
  final String? winnerUid;
  final int moveCount;
  final Map<String, String> symbolsByUid;

  const Game({
    required this.id,
    required this.board,
    required this.currentTurnUid,
    required this.status,
    required this.result,
    required this.winnerUid,
    required this.moveCount,
    required this.symbolsByUid,
  });

  factory Game.emptyLocal() => const Game(
        id: 'local',
        board: [
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
        ],
        currentTurnUid: 'local_x',
        status: GameStatus.playing,
        result: GameResult.none,
        winnerUid: null,
        moveCount: 0,
        symbolsByUid: {'local_x': 'X', 'local_o': 'O'},
      );

  @override
  List<Object?> get props => [
        id,
        board,
        currentTurnUid,
        status,
        result,
        winnerUid,
        moveCount,
        symbolsByUid,
      ];
}
