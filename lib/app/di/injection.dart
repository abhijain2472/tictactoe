import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get_it/get_it.dart';

import '../../core/utils/room_code_generator.dart';
import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in_guest_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/game/data/datasources/realtime_database_game_datasource.dart';
import '../../features/game/data/repositories/game_repository_impl.dart';
import '../../features/game/domain/repositories/game_repository.dart';
import '../../features/game/domain/usecases/compute_game_result_usecase.dart';
import '../../features/game/domain/usecases/observe_game_usecase.dart';
import '../../features/game/domain/usecases/submit_move_usecase.dart';
import '../../features/game/presentation/bloc/online_game_bloc.dart';
import '../../features/game/presentation/cubit/local_game_cubit.dart';
import '../../features/matchmaking/data/datasources/realtime_database_matchmaking_datasource.dart';
import '../../features/matchmaking/data/repositories/matchmaking_repository_impl.dart';
import '../../features/matchmaking/domain/repositories/matchmaking_repository.dart';
import '../../features/matchmaking/domain/usecases/join_queue_usecase.dart';
import '../../features/matchmaking/domain/usecases/leave_queue_usecase.dart';
import '../../features/matchmaking/presentation/cubit/matchmaking_cubit.dart';
import '../../features/rooms/data/datasources/realtime_database_room_datasource.dart';
import '../../features/rooms/data/repositories/room_repository_impl.dart';
import '../../features/rooms/domain/repositories/room_repository.dart';
import '../../features/rooms/domain/usecases/create_room_usecase.dart';
import '../../features/rooms/domain/usecases/join_room_usecase.dart';
import '../../features/rooms/presentation/cubit/room_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (sl.isRegistered<FirebaseAuth>()) {
    return;
  }

  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseDatabase>(() => FirebaseDatabase.instance);
  sl.registerLazySingleton(RoomCodeGenerator.new);

  sl.registerLazySingleton(() => FirebaseAuthDataSource(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  sl.registerLazySingleton(() => RealtimeDatabaseGameDataSource(sl()));
  sl.registerLazySingleton<GameRepository>(() => GameRepositoryImpl(sl()));

  sl.registerLazySingleton(
    () => RealtimeDatabaseRoomDataSource(
        db: sl(), generator: sl(), gameRepository: sl()),
  );
  sl.registerLazySingleton<RoomRepository>(() => RoomRepositoryImpl(sl()));

  sl.registerLazySingleton(
    () => RealtimeDatabaseMatchmakingDataSource(db: sl(), gameRepository: sl()),
  );
  sl.registerLazySingleton<MatchmakingRepository>(
      () => MatchmakingRepositoryImpl(sl()));

  sl.registerFactory(() => SignInGuestUseCase(sl()));
  sl.registerFactory(() => ObserveGameUseCase(sl()));
  sl.registerFactory(() => SubmitMoveUseCase(sl()));
  sl.registerFactory(() => CreateRoomUseCase(sl()));
  sl.registerFactory(() => JoinRoomUseCase(sl()));
  sl.registerFactory(() => JoinQueueUseCase(sl()));
  sl.registerFactory(() => LeaveQueueUseCase(sl()));

  sl.registerFactory(() => AuthCubit(sl()));
  sl.registerFactory(() => LocalGameCubit(ComputeGameResultUseCase()));
  sl.registerFactory(
    () => OnlineGameBloc(
        observeGame: sl(), submitMove: sl(), authRepository: sl()),
  );
  sl.registerFactory(
    () => RoomCubit(createRoom: sl(), joinRoom: sl(), authRepository: sl()),
  );
  sl.registerFactory(
    () => MatchmakingCubit(
        joinQueue: sl(),
        leaveQueue: sl(),
        repository: sl(),
        authRepository: sl()),
  );
}
