import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/game.dart';
import '../../domain/usecases/observe_game_usecase.dart';
import '../../domain/usecases/submit_move_usecase.dart';
import 'online_game_event.dart';
import 'online_game_state.dart';

class OnlineGameBloc extends Bloc<OnlineGameEvent, OnlineGameState> {
  final ObserveGameUseCase observeGame;
  final SubmitMoveUseCase submitMove;
  final AuthRepository authRepository;
  StreamSubscription<Game>? _sub;

  OnlineGameBloc({
    required this.observeGame,
    required this.submitMove,
    required this.authRepository,
  }) : super(const OnlineGameState()) {
    on<ObserveGameStarted>(_onObserveStarted);
    on<CellTapped>(_onCellTapped);
  }

  Future<void> _onObserveStarted(
    ObserveGameStarted event,
    Emitter<OnlineGameState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    await _sub?.cancel();
    _sub = observeGame(event.gameId).listen(
      (game) => emit(
          state.copyWith(game: game, isLoading: false, errorMessage: null)),
      onError: (_) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Realtime sync failed',
        ),
      ),
    );
  }

  Future<void> _onCellTapped(
      CellTapped event, Emitter<OnlineGameState> emit) async {
    final game = state.game;
    final uid = authRepository.currentUser()?.uid;
    if (game == null || uid == null || game.status != GameStatus.playing) {
      return;
    }

    emit(state.copyWith(isSubmittingMove: true, errorMessage: null));
    try {
      await submitMove(gameId: game.id, uid: uid, index: event.index);
      emit(state.copyWith(isSubmittingMove: false));
    } catch (_) {
      emit(state.copyWith(
          isSubmittingMove: false,
          errorMessage: 'Invalid move or network issue'));
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
