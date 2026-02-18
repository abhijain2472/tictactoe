import 'package:firebase_database/firebase_database.dart';

import '../../../../core/constants/firebase_paths.dart';
import '../../../../core/utils/room_code_generator.dart';
import '../../../game/domain/repositories/game_repository.dart';

class RealtimeDatabaseRoomDataSource {
  final FirebaseDatabase db;
  final RoomCodeGenerator generator;
  final GameRepository gameRepository;

  RealtimeDatabaseRoomDataSource({
    required this.db,
    required this.generator,
    required this.gameRepository,
  });

  Future<String> createPrivateRoom(String hostUid) async {
    final roomCode = generator.generate();
    final roomRef = db.ref('${FirebasePaths.privateRooms}/$roomCode');
    final gameId = await gameRepository.createGame(
      playerXUid: hostUid,
      playerOUid: '__PENDING__',
      mode: 'private',
    );

    await roomRef.set({
      'roomCode': roomCode,
      'hostUid': hostUid,
      'guestUid': '',
      'status': 'waiting',
      'gameId': gameId,
      'createdAt': ServerValue.timestamp,
    });

    return roomCode;
  }

  Future<String> joinPrivateRoom(
      {required String roomCode, required String guestUid}) async {
    final roomRef = db.ref('${FirebasePaths.privateRooms}/$roomCode');
    final roomSnapshot = await roomRef.get();
    if (!roomSnapshot.exists) {
      throw StateError('Room not found');
    }
    final room = Map<String, dynamic>.from(roomSnapshot.value as Map);
    final guest = room['guestUid'] as String? ?? '';
    if (guest.isNotEmpty) {
      throw StateError('Room is full');
    }

    await roomRef.update({'guestUid': guestUid, 'status': 'active'});
    final gameId = room['gameId'] as String;
    final gameRef = db.ref('${FirebasePaths.games}/$gameId');
    await gameRef.child('players/__PENDING__').remove();
    await gameRef.update({
      'players/$guestUid': {'symbol': 'O', 'state': 'playing'},
      'status': 'playing',
      'currentTurn': room['hostUid'],
      'rematch/$guestUid': false,
    });

    return gameId;
  }
}
