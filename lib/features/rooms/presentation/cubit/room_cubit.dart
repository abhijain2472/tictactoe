import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/usecases/create_room_usecase.dart';
import '../../domain/usecases/join_room_usecase.dart';

class RoomState extends Equatable {
  final bool loading;
  final String? roomCode;
  final String? gameId;
  final String? error;

  const RoomState({
    this.loading = false,
    this.roomCode,
    this.gameId,
    this.error,
  });

  RoomState copyWith({
    bool? loading,
    String? roomCode,
    String? gameId,
    String? error,
  }) {
    return RoomState(
      loading: loading ?? this.loading,
      roomCode: roomCode ?? this.roomCode,
      gameId: gameId ?? this.gameId,
      error: error,
    );
  }

  @override
  List<Object?> get props => [loading, roomCode, gameId, error];
}

class RoomCubit extends Cubit<RoomState> {
  final CreateRoomUseCase createRoom;
  final JoinRoomUseCase joinRoom;
  final AuthRepository authRepository;

  RoomCubit({
    required this.createRoom,
    required this.joinRoom,
    required this.authRepository,
  }) : super(const RoomState());

  Future<void> createPrivateRoom() async {
    final uid = authRepository.currentUser()?.uid;
    if (uid == null) {
      emit(state.copyWith(error: 'Sign-in required'));
      return;
    }

    emit(state.copyWith(loading: true, error: null));
    try {
      final code = await createRoom(uid);
      emit(state.copyWith(loading: false, roomCode: code, error: null));
    } catch (_) {
      emit(state.copyWith(loading: false, error: 'Unable to create room'));
    }
  }

  Future<void> joinPrivateRoom(String roomCode) async {
    final uid = authRepository.currentUser()?.uid;
    if (uid == null) {
      emit(state.copyWith(error: 'Sign-in required'));
      return;
    }

    emit(state.copyWith(loading: true, error: null));
    try {
      final gameId =
          await joinRoom(roomCode: roomCode.toUpperCase(), guestUid: uid);
      emit(state.copyWith(loading: false, gameId: gameId, error: null));
    } catch (_) {
      emit(state.copyWith(
          loading: false, error: 'Invalid room code or room full'));
    }
  }
}
