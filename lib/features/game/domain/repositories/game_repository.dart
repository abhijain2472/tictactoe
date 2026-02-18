import '../entities/game.dart';

abstract class GameRepository {
  Stream<Game> observeGame(String gameId);

  Future<void> submitMove({
    required String gameId,
    required String uid,
    required int index,
  });

  Future<String> createGame({
    required String playerXUid,
    required String playerOUid,
    required String mode,
  });

  Future<void> requestRematch({
    required String gameId,
    required String uid,
  });
}
