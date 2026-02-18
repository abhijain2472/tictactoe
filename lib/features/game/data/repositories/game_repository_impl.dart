import '../../domain/entities/game.dart';
import '../../domain/repositories/game_repository.dart';
import '../datasources/realtime_database_game_datasource.dart';
import '../models/game_model.dart';

class GameRepositoryImpl implements GameRepository {
  final RealtimeDatabaseGameDataSource dataSource;

  GameRepositoryImpl(this.dataSource);

  @override
  Future<String> createGame({
    required String playerXUid,
    required String playerOUid,
    required String mode,
  }) {
    return dataSource.createGame(
        playerXUid: playerXUid, playerOUid: playerOUid, mode: mode);
  }

  @override
  Stream<Game> observeGame(String gameId) {
    return dataSource.observeGameRaw(gameId).map((event) {
      final map =
          Map<dynamic, dynamic>.from((event.snapshot.value as Map?) ?? {});
      return GameModel.fromMap(gameId, map);
    });
  }

  @override
  Future<void> requestRematch({required String gameId, required String uid}) {
    return dataSource.requestRematch(gameId: gameId, uid: uid);
  }

  @override
  Future<void> submitMove(
      {required String gameId, required String uid, required int index}) {
    return dataSource.submitMove(gameId: gameId, uid: uid, index: index);
  }
}
