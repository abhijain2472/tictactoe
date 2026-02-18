import 'package:firebase_database/firebase_database.dart';

import '../../../../core/constants/firebase_paths.dart';

class RealtimeDatabaseGameDataSource {
  final FirebaseDatabase db;

  RealtimeDatabaseGameDataSource(this.db);

  Stream<dynamic> observeGameRaw(String gameId) {
    return db.ref('${FirebasePaths.games}/$gameId').onValue;
  }

  Future<String> createGame({
    required String playerXUid,
    required String playerOUid,
    required String mode,
  }) async {
    final ref = db.ref(FirebasePaths.games).push();
    final gameId = ref.key!;
    await ref.set({
      'mode': mode,
      'status': 'playing',
      'board': List.filled(9, ''),
      'currentTurn': playerXUid,
      'players': {
        playerXUid: {'symbol': 'X', 'state': 'playing'},
        playerOUid: {'symbol': 'O', 'state': 'playing'},
      },
      'winnerUid': '',
      'result': 'none',
      'moveCount': 0,
      'lastMoveAt': ServerValue.timestamp,
      'rematch': {playerXUid: false, playerOUid: false},
    });
    return gameId;
  }

  Future<void> submitMove({
    required String gameId,
    required String uid,
    required int index,
  }) async {
    final ref = db.ref('${FirebasePaths.games}/$gameId');
    final tx = await ref.runTransaction((raw) {
      final data = Map<String, dynamic>.from(raw as Map? ?? {});
      if (data.isEmpty || data['status'] != 'playing') {
        return Transaction.abort();
      }
      if (data['currentTurn'] != uid) {
        return Transaction.abort();
      }
      final board = List<String>.from(data['board'] as List);
      if (board[index].isNotEmpty) {
        return Transaction.abort();
      }
      final players = Map<String, dynamic>.from(data['players'] as Map);
      final symbol = (players[uid] as Map)['symbol'] as String;
      board[index] = symbol;
      data['board'] = board;
      data['moveCount'] = (data['moveCount'] as int) + 1;
      data['lastMoveAt'] = ServerValue.timestamp;

      final result = _computeResult(board);
      if (result == 'none') {
        final next = players.keys.firstWhere((k) => k != uid);
        data['currentTurn'] = next;
      } else {
        data['status'] = 'finished';
        data['result'] = result;
        data['winnerUid'] = result == 'draw' ? '' : uid;
      }
      return Transaction.success(data);
    });

    if (!tx.committed) {
      throw StateError('Move rejected');
    }
  }

  Future<void> requestRematch({
    required String gameId,
    required String uid,
  }) async {
    final rematchRef = db.ref('${FirebasePaths.games}/$gameId/rematch/$uid');
    await rematchRef.set(true);
  }

  String _computeResult(List<String> board) {
    const wins = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (final line in wins) {
      final a = board[line[0]];
      if (a.isNotEmpty && a == board[line[1]] && a == board[line[2]]) {
        return a == 'X' ? 'xWins' : 'oWins';
      }
    }
    return board.any((e) => e.isEmpty) ? 'none' : 'draw';
  }
}
