import '../../domain/repositories/room_repository.dart';
import '../datasources/realtime_database_room_datasource.dart';

class RoomRepositoryImpl implements RoomRepository {
  final RealtimeDatabaseRoomDataSource dataSource;

  RoomRepositoryImpl(this.dataSource);

  @override
  Future<String> createPrivateRoom(String hostUid) =>
      dataSource.createPrivateRoom(hostUid);

  @override
  Future<String> joinPrivateRoom(
      {required String roomCode, required String guestUid}) {
    return dataSource.joinPrivateRoom(roomCode: roomCode, guestUid: guestUid);
  }
}
