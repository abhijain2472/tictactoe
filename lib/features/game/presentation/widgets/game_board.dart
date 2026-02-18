import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/game.dart';

class GameBoard extends StatelessWidget {
  final List<CellValue> board;
  final ValueChanged<int> onTap;
  final bool enabled;

  const GameBoard({
    super.key,
    required this.board,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 9,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemBuilder: (_, index) {
          final value = board[index];
          return GestureDetector(
            onTap:
                enabled && value == CellValue.empty ? () => onTap(index) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 120),
                  child: _symbol(value),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _symbol(CellValue value) {
    switch (value) {
      case CellValue.x:
        return Text('X',
            key: const ValueKey('x'), style: AppTypography.symbolX);
      case CellValue.o:
        return Text('O',
            key: const ValueKey('o'), style: AppTypography.symbolO);
      case CellValue.empty:
        return const SizedBox.shrink();
    }
  }
}
