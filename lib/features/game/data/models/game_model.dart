import '../../domain/entities/game.dart';

class GameModel {
  static Game fromMap(String id, Map<dynamic, dynamic> map) {
    final boardRaw = (map['board'] as List<dynamic>? ?? List.filled(9, ''));
    final board = boardRaw.map((e) {
      if (e == 'X') {
        return CellValue.x;
      }
      if (e == 'O') {
        return CellValue.o;
      }
      return CellValue.empty;
    }).toList(growable: false);

    final result = switch (map['result']) {
      'xWins' => GameResult.xWins,
      'oWins' => GameResult.oWins,
      'draw' => GameResult.draw,
      _ => GameResult.none,
    };

    final status = switch (map['status']) {
      'waiting' => GameStatus.waiting,
      'finished' => GameStatus.finished,
      _ => GameStatus.playing,
    };

    final players = Map<String, dynamic>.from(map['players'] as Map? ?? {});
    final symbolsByUid = <String, String>{};
    for (final entry in players.entries) {
      final value = Map<String, dynamic>.from(entry.value as Map);
      symbolsByUid[entry.key] = value['symbol'] as String? ?? '';
    }

    return Game(
      id: id,
      board: board,
      currentTurnUid: map['currentTurn'] as String? ?? '',
      status: status,
      result: result,
      winnerUid: (map['winnerUid'] as String?)?.isEmpty == true
          ? null
          : map['winnerUid'] as String?,
      moveCount: map['moveCount'] as int? ?? 0,
      symbolsByUid: symbolsByUid,
    );
  }
}
