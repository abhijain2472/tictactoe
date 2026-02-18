import 'package:firebase_database/firebase_database.dart';

import '../../../../core/constants/firebase_paths.dart';
import '../../../game/domain/repositories/game_repository.dart';

class RealtimeDatabaseMatchmakingDataSource {
  final FirebaseDatabase db;
  final GameRepository gameRepository;

  RealtimeDatabaseMatchmakingDataSource({
    required this.db,
    required this.gameRepository,
  });

  Future<void> joinQueue(String uid) async {
    await db.ref('${FirebasePaths.matchmakingQueue}/$uid').set({
      'uid': uid,
      'status': 'searching',
      'enqueuedAt': ServerValue.timestamp,
    });
  }

  Future<void> leaveQueue(String uid) async {
    await db.ref('${FirebasePaths.matchmakingQueue}/$uid').remove();
  }

  Future<String?> tryMatch(String uid) async {
    final queueRef = db.ref(FirebasePaths.matchmakingQueue);
    final snap =
        await queueRef.orderByChild('enqueuedAt').limitToFirst(20).get();
    if (!snap.exists) {
      return null;
    }

    final queue = Map<dynamic, dynamic>.from(snap.value as Map);
    String? targetUid;
    for (final entry in queue.entries) {
      final candidateUid = entry.key as String;
      if (candidateUid != uid) {
        targetUid = candidateUid;
        break;
      }
    }

    if (targetUid == null) {
      return null;
    }

    final lockRef = db.ref('matchmakingLocks/$targetUid');
    final lockTx = await lockRef.runTransaction((value) {
      if (value != null) {
        return Transaction.abort();
      }
      return Transaction.success(
          {'lockedBy': uid, 'lockedAt': ServerValue.timestamp});
    });

    if (!lockTx.committed) {
      return null;
    }

    try {
      final gameId = await gameRepository.createGame(
        playerXUid: uid,
        playerOUid: targetUid,
        mode: 'matchmaking',
      );
      await queueRef.child(uid).remove();
      await queueRef.child(targetUid).remove();
      return gameId;
    } finally {
      await lockRef.remove();
    }
  }
}
