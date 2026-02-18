import '../repositories/game_repository.dart';

class SubmitMoveUseCase {
  final GameRepository repository;

  SubmitMoveUseCase(this.repository);

  Future<void> call({
    required String gameId,
    required String uid,
    required int index,
  }) {
    return repository.submitMove(gameId: gameId, uid: uid, index: index);
  }
}
