import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/matchmaking_cubit.dart';

class MatchmakingPage extends StatelessWidget {
  const MatchmakingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthCubit>()..ensureGuestSignedIn()),
        BlocProvider(create: (_) => sl<MatchmakingCubit>()),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Random Matchmaking')),
        body: BlocListener<MatchmakingCubit, MatchmakingState>(
          listener: (context, state) {
            if (state.gameId != null) {
              Navigator.pushNamed(context, AppRouter.onlineGame,
                  arguments: state.gameId!);
            }
          },
          child: BlocBuilder<MatchmakingCubit, MatchmakingState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Find another online player',
                        style: AppTypography.section),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      state.searching
                          ? 'Searching for a match...'
                          : 'Tap start to enter queue',
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: state.searching
                            ? null
                            : () =>
                                context.read<MatchmakingCubit>().startSearch(),
                        child: const Text('Start Matchmaking'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: state.searching
                            ? () =>
                                context.read<MatchmakingCubit>().stopSearch()
                            : null,
                        child: const Text('Cancel'),
                      ),
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(state.error!, style: AppTypography.body),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
