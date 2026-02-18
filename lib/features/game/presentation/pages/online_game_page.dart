import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/game.dart';
import '../bloc/online_game_bloc.dart';
import '../bloc/online_game_event.dart';
import '../bloc/online_game_state.dart';
import '../widgets/game_board.dart';

class OnlineGamePage extends StatelessWidget {
  final String gameId;

  const OnlineGamePage({super.key, required this.gameId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OnlineGameBloc>()..add(ObserveGameStarted(gameId)),
      child: const _OnlineGameView(),
    );
  }
}

class _OnlineGameView extends StatelessWidget {
  const _OnlineGameView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Online Match')),
      body: BlocBuilder<OnlineGameBloc, OnlineGameState>(
        builder: (context, state) {
          final game = state.game;
          if (state.isLoading || game == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_statusText(game), style: AppTypography.section),
                const SizedBox(height: AppSpacing.md),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Text(state.errorMessage!, style: AppTypography.body),
                  ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: GameBoard(
                        board: game.board,
                        enabled: game.status == GameStatus.playing,
                        onTap: (i) =>
                            context.read<OnlineGameBloc>().add(CellTapped(i)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _statusText(Game game) {
    switch (game.result) {
      case GameResult.none:
        return 'Game in progress';
      case GameResult.xWins:
        return 'X wins';
      case GameResult.oWins:
        return 'O wins';
      case GameResult.draw:
        return 'Draw';
    }
  }
}
