import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/room_cubit.dart';

class PrivateRoomPage extends StatefulWidget {
  const PrivateRoomPage({super.key});

  @override
  State<PrivateRoomPage> createState() => _PrivateRoomPageState();
}

class _PrivateRoomPageState extends State<PrivateRoomPage> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthCubit>()..ensureGuestSignedIn()),
        BlocProvider(create: (_) => sl<RoomCubit>()),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Private Room')),
        body: BlocListener<RoomCubit, RoomState>(
          listener: (context, state) {
            if (state.gameId != null) {
              Navigator.pushNamed(context, AppRouter.onlineGame,
                  arguments: state.gameId!);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: BlocBuilder<RoomCubit, RoomState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Create or join with room code',
                        style: AppTypography.section),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: state.loading
                            ? null
                            : () =>
                                context.read<RoomCubit>().createPrivateRoom(),
                        child: const Text('Create Room'),
                      ),
                    ),
                    if (state.roomCode != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text('Room Code: ${state.roomCode!}',
                          style: AppTypography.body),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    TextField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      decoration:
                          const InputDecoration(labelText: 'Enter room code'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonal(
                        onPressed: state.loading
                            ? null
                            : () => context
                                .read<RoomCubit>()
                                .joinPrivateRoom(_codeController.text.trim()),
                        child: const Text('Join Room'),
                      ),
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(state.error!, style: AppTypography.body),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
