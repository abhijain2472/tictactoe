sealed class OnlineGameEvent {}

class ObserveGameStarted extends OnlineGameEvent {
  final String gameId;

  ObserveGameStarted(this.gameId);
}

class CellTapped extends OnlineGameEvent {
  final int index;

  CellTapped(this.index);
}

class RematchRequested extends OnlineGameEvent {}
