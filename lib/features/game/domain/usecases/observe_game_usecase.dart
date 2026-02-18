import '../entities/game.dart';
import '../repositories/game_repository.dart';

class ObserveGameUseCase {
  final GameRepository repository;

  ObserveGameUseCase(this.repository);

  Stream<Game> call(String gameId) => repository.observeGame(gameId);
}
