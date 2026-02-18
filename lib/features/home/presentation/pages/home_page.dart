import 'package:flutter/material.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xl),
              Text('TicTacToe Pro', style: AppTypography.title),
              const SizedBox(height: AppSpacing.sm),
              Text('Choose your mode', style: AppTypography.body),
              const SizedBox(height: AppSpacing.xxl),
              _modeButton(
                context: context,
                title: 'Local Mode',
                subtitle: '2 players on one device',
                route: AppRouter.local,
              ),
              const SizedBox(height: AppSpacing.md),
              _modeButton(
                context: context,
                title: 'Private Room',
                subtitle: 'Create or join by room code',
                route: AppRouter.privateRoom,
              ),
              const SizedBox(height: AppSpacing.md),
              _modeButton(
                context: context,
                title: 'Random Matchmaking',
                subtitle: 'Find another online player',
                route: AppRouter.matchmaking,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String route,
  }) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.tonal(
        onPressed: () => Navigator.pushNamed(context, route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              const SizedBox(height: AppSpacing.xs),
              Text(subtitle),
            ],
          ),
        ),
      ),
    );
  }
}
