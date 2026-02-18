import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/game.dart';
import '../../domain/usecases/compute_game_result_usecase.dart';

class LocalGameState extends Equatable {
  final List<CellValue> board;
  final CellValue currentTurn;
  final GameResult result;

  const LocalGameState({
    required this.board,
    required this.currentTurn,
    required this.result,
  });

  factory LocalGameState.initial() => const LocalGameState(
        board: [
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
          CellValue.empty,
        ],
        currentTurn: CellValue.x,
        result: GameResult.none,
      );

  @override
  List<Object?> get props => [board, currentTurn, result];
}

class LocalGameCubit extends Cubit<LocalGameState> {
  final ComputeGameResultUseCase computeGameResult;

  LocalGameCubit(this.computeGameResult) : super(LocalGameState.initial());

  void tapCell(int index) {
    if (state.result != GameResult.none ||
        state.board[index] != CellValue.empty) {
      return;
    }

    final updated = [...state.board]..[index] = state.currentTurn;
    final result = computeGameResult(updated);
    final next = state.currentTurn == CellValue.x ? CellValue.o : CellValue.x;

    emit(LocalGameState(board: updated, currentTurn: next, result: result));
  }

  void reset() => emit(LocalGameState.initial());
}
