import '../../domain/repositories/matchmaking_repository.dart';
import '../datasources/realtime_database_matchmaking_datasource.dart';

class MatchmakingRepositoryImpl implements MatchmakingRepository {
  final RealtimeDatabaseMatchmakingDataSource dataSource;

  MatchmakingRepositoryImpl(this.dataSource);

  @override
  Future<void> joinQueue(String uid) => dataSource.joinQueue(uid);

  @override
  Future<void> leaveQueue(String uid) => dataSource.leaveQueue(uid);

  @override
  Future<String?> tryMatch(String uid) => dataSource.tryMatch(uid);
}
