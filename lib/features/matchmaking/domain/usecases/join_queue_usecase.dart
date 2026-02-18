import '../repositories/matchmaking_repository.dart';

class JoinQueueUseCase {
  final MatchmakingRepository repository;

  JoinQueueUseCase(this.repository);

  Future<void> call(String uid) => repository.joinQueue(uid);
}
