import '../repositories/room_repository.dart';

class JoinRoomUseCase {
  final RoomRepository repository;

  JoinRoomUseCase(this.repository);

  Future<String> call({required String roomCode, required String guestUid}) {
    return repository.joinPrivateRoom(roomCode: roomCode, guestUid: guestUid);
  }
}
