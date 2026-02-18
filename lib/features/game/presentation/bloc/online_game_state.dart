import 'package:equatable/equatable.dart';

import '../../domain/entities/game.dart';

class OnlineGameState extends Equatable {
  final Game? game;
  final bool isLoading;
  final bool isSubmittingMove;
  final String? errorMessage;

  const OnlineGameState({
    this.game,
    this.isLoading = false,
    this.isSubmittingMove = false,
    this.errorMessage,
  });

  OnlineGameState copyWith({
    Game? game,
    bool? isLoading,
    bool? isSubmittingMove,
    String? errorMessage,
  }) {
    return OnlineGameState(
      game: game ?? this.game,
      isLoading: isLoading ?? this.isLoading,
      isSubmittingMove: isSubmittingMove ?? this.isSubmittingMove,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [game, isLoading, isSubmittingMove, errorMessage];
}
