import '../repositories/matchmaking_repository.dart';

class LeaveQueueUseCase {
  final MatchmakingRepository repository;

  LeaveQueueUseCase(this.repository);

  Future<void> call(String uid) => repository.leaveQueue(uid);
}
