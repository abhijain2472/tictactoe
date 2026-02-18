abstract class MatchmakingRepository {
  Future<void> joinQueue(String uid);
  Future<void> leaveQueue(String uid);
  Future<String?> tryMatch(String uid);
}
