import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/usecases/join_queue_usecase.dart';
import '../../domain/usecases/leave_queue_usecase.dart';
import '../../domain/repositories/matchmaking_repository.dart';

class MatchmakingState extends Equatable {
  final bool searching;
  final String? gameId;
  final String? error;

  const MatchmakingState({
    this.searching = false,
    this.gameId,
    this.error,
  });

  MatchmakingState copyWith({
    bool? searching,
    String? gameId,
    String? error,
  }) {
    return MatchmakingState(
      searching: searching ?? this.searching,
      gameId: gameId ?? this.gameId,
      error: error,
    );
  }

  @override
  List<Object?> get props => [searching, gameId, error];
}

class MatchmakingCubit extends Cubit<MatchmakingState> {
  final JoinQueueUseCase joinQueue;
  final LeaveQueueUseCase leaveQueue;
  final MatchmakingRepository repository;
  final AuthRepository authRepository;
  Timer? _timer;

  MatchmakingCubit({
    required this.joinQueue,
    required this.leaveQueue,
    required this.repository,
    required this.authRepository,
  }) : super(const MatchmakingState());

  Future<void> startSearch() async {
    final uid = authRepository.currentUser()?.uid;
    if (uid == null) {
      emit(state.copyWith(error: 'Sign-in required'));
      return;
    }

    emit(state.copyWith(searching: true, error: null));
    await joinQueue(uid);

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (!state.searching) {
        return;
      }
      final gameId = await repository.tryMatch(uid);
      if (gameId != null) {
        emit(state.copyWith(searching: false, gameId: gameId));
      }
    });
  }

  Future<void> stopSearch() async {
    final uid = authRepository.currentUser()?.uid;
    _timer?.cancel();
    if (uid != null) {
      await leaveQueue(uid);
    }
    emit(state.copyWith(searching: false));
  }

  @override
  Future<void> close() async {
    await stopSearch();
    return super.close();
  }
}
