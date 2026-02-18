abstract class RoomRepository {
  Future<String> createPrivateRoom(String hostUid);
  Future<String> joinPrivateRoom(
      {required String roomCode, required String guestUid});
}
