import '../repositories/room_repository.dart';

class CreateRoomUseCase {
  final RoomRepository repository;

  CreateRoomUseCase(this.repository);

  Future<String> call(String hostUid) => repository.createPrivateRoom(hostUid);
}
