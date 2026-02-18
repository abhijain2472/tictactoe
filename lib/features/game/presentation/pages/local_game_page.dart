import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/game.dart';
import '../cubit/local_game_cubit.dart';
import '../widgets/game_board.dart';

class LocalGamePage extends StatelessWidget {
  const LocalGamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LocalGameCubit>(),
      child: const _LocalGameView(),
    );
  }
}

class _LocalGameView extends StatelessWidget {
  const _LocalGameView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Mode')),
      body: BlocBuilder<LocalGameCubit, LocalGameState>(
        builder: (context, state) {
          final status = _statusText(state);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Play on one device', style: AppTypography.section),
                  const SizedBox(height: AppSpacing.xs),
                  Text(status,
                      style: AppTypography.body
                          .copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: AppSpacing.xl),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: GameBoard(
                          board: state.board,
                          enabled: state.result == GameResult.none,
                          onTap: (i) =>
                              context.read<LocalGameCubit>().tapCell(i),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.read<LocalGameCubit>().reset(),
                      child: const Text('Reset Game'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _statusText(LocalGameState state) {
    switch (state.result) {
      case GameResult.none:
        return 'Turn: ${state.currentTurn == CellValue.x ? 'X' : 'O'}';
      case GameResult.xWins:
        return 'X wins';
      case GameResult.oWins:
        return 'O wins';
      case GameResult.draw:
        return 'It\'s a draw';
    }
  }
}
