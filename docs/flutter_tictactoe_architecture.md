# Flutter Tic Tac Toe - Production Architecture Blueprint

## 1) System Overview

This design targets a scalable mobile-first Tic Tac Toe app with three modes:

- Local Mode (same device)
- Online Private Room (create/join with room code)
- Random Matchmaking (auto-pair online players)

Tech stack:

- Flutter (presentation)
- BLoC/Cubit (state)
- Clean Architecture (presentation/domain/data)
- Firebase Auth (anonymous + optional provider sign-in)
- Firebase Realtime Database (RTDB) for live sync
- GetIt + injectable-style DI

Primary goals:

- Low-latency live gameplay
- Clear separation of concerns
- Testable domain logic
- Fault-tolerant realtime flows (disconnect/reconnect)

---

## 2) Clean Architecture Layers

## Presentation Layer

Responsibilities:

- UI widgets, navigation, theming, animations
- Cubit/BLoC for screen/game state orchestration
- User intent mapping to domain use-cases

Core BLoCs/Cubits:

- `AuthCubit` (guest login, optional account login state)
- `HomeCubit` (mode selection, room input)
- `LocalGameCubit` (local-only game state)
- `OnlineGameBloc` (match events, move submit, sync updates, reconnect)
- `MatchmakingCubit` (queue join/leave, pairing state)
- `ConnectivityCubit` (network reachability + quality hints)

## Domain Layer

Responsibilities:

- Pure business logic and rules
- Entities/value objects
- Repository contracts
- Use-cases (one action per class)

Examples:

- `CreatePrivateRoomUseCase`
- `JoinPrivateRoomUseCase`
- `JoinMatchmakingQueueUseCase`
- `SubmitMoveUseCase`
- `ObserveGameUseCase`
- `ResetGameUseCase`
- `UpdatePresenceUseCase`
- `ComputeGameResultUseCase`

## Data Layer

Responsibilities:

- Firebase implementations of repository contracts
- DTO <-> Entity mapping
- Realtime subscriptions and transaction safety
- Presence (`.info/connected`) handling

Data sources:

- `FirebaseAuthDataSource`
- `RealtimeDatabaseGameDataSource`
- `RealtimeDatabaseMatchmakingDataSource`

---

## 3) Suggested Folder Structure

```text
lib/
  app/
    app.dart
    router/
      app_router.dart
    di/
      injection.dart
    theme/
      app_colors.dart
      app_typography.dart
      app_spacing.dart
      app_theme.dart
      app_components.dart

  core/
    error/
      failures.dart
      exceptions.dart
    network/
      connectivity_service.dart
    utils/
      result.dart
      room_code_generator.dart
      time_provider.dart
    constants/
      firebase_paths.dart

  features/
    auth/
      presentation/
        cubit/auth_cubit.dart
        pages/auth_gate_page.dart
      domain/
        entities/player_identity.dart
        repositories/auth_repository.dart
        usecases/sign_in_guest.dart
        usecases/sign_in_with_provider.dart
      data/
        datasources/firebase_auth_datasource.dart
        repositories/auth_repository_impl.dart
        models/player_identity_model.dart

    game/
      presentation/
        bloc/online_game_bloc.dart
        bloc/online_game_event.dart
        bloc/online_game_state.dart
        cubit/local_game_cubit.dart
        pages/local_game_page.dart
        pages/online_game_page.dart
        widgets/game_board.dart
        widgets/player_header.dart
        widgets/status_banner.dart
      domain/
        entities/game.dart
        entities/game_cell.dart
        entities/game_result.dart
        entities/player.dart
        repositories/game_repository.dart
        usecases/observe_game.dart
        usecases/submit_move.dart
        usecases/reset_game.dart
        usecases/compute_game_result.dart
      data/
        datasources/realtime_database_game_datasource.dart
        models/game_model.dart
        models/move_model.dart
        repositories/game_repository_impl.dart

    rooms/
      presentation/
        cubit/room_cubit.dart
        pages/private_room_page.dart
      domain/
        entities/private_room.dart
        repositories/room_repository.dart
        usecases/create_room.dart
        usecases/join_room.dart
      data/
        datasources/realtime_database_room_datasource.dart
        repositories/room_repository_impl.dart

    matchmaking/
      presentation/
        cubit/matchmaking_cubit.dart
        pages/matchmaking_page.dart
      domain/
        entities/match_ticket.dart
        repositories/matchmaking_repository.dart
        usecases/join_queue.dart
        usecases/leave_queue.dart
      data/
        datasources/realtime_database_matchmaking_datasource.dart
        repositories/matchmaking_repository_impl.dart

    presence/
      domain/
        repositories/presence_repository.dart
        usecases/set_online_presence.dart
      data/
        datasources/realtime_database_presence_datasource.dart
        repositories/presence_repository_impl.dart

  main.dart

test/
  unit/
    features/game/domain/usecases/compute_game_result_test.dart
    features/game/presentation/cubit/local_game_cubit_test.dart
  widget/
    features/game/presentation/pages/local_game_page_test.dart
  integration/
    online_game_sync_test.dart
```

---

## 4) Firebase Realtime Database Schema

```json
{
  "users": {
    "{uid}": {
      "displayName": "Guest-1234",
      "photoUrl": "",
      "isGuest": true,
      "lastSeenAt": 1739870000000
    }
  },
  "presence": {
    "{uid}": {
      "state": "online",
      "lastChangedAt": 1739870000000
    }
  },
  "privateRooms": {
    "{roomCode}": {
      "roomCode": "A7K9P2",
      "hostUid": "uidA",
      "guestUid": "uidB",
      "status": "waiting",
      "gameId": "game_001",
      "createdAt": 1739870000000
    }
  },
  "games": {
    "{gameId}": {
      "mode": "private",
      "status": "playing",
      "board": ["", "", "", "", "", "", "", "", ""],
      "currentTurn": "uidA",
      "players": {
        "uidA": {"symbol": "X", "state": "playing"},
        "uidB": {"symbol": "O", "state": "playing"}
      },
      "winnerUid": "",
      "result": "none",
      "moveCount": 0,
      "lastMoveAt": 1739870000000,
      "rematch": {
        "uidA": false,
        "uidB": false
      }
    }
  },
  "matchmakingQueue": {
    "{uid}": {
      "uid": "uidA",
      "enqueuedAt": 1739870000000,
      "status": "searching"
    }
  },
  "matchmakingLocks": {
    "{uid}": {
      "lockedBy": "uidOther",
      "lockedAt": 1739870000000
    }
  }
}
```

Indexes/rules (high-level):

- Index `privateRooms/roomCode`
- Index `matchmakingQueue/enqueuedAt`
- Restrict writes so only participating users can update their game node
- Use RTDB transactions for move writes and matchmaking pairing to avoid race conditions

---

## 5) Data Flow by Feature

## Local Mode Flow

1. User opens local mode.
2. `LocalGameCubit` initializes empty board.
3. On tap, cubit validates move, applies symbol, computes win/draw via domain use-case.
4. UI animates symbol placement and result banner.
5. Reset starts a fresh in-memory board.

No backend dependency.

## Private Room Flow

1. Host creates room:
- Generate room code (6 chars, no ambiguous letters).
- Create `privateRooms/{roomCode}` and `games/{gameId}`.
2. Guest joins with code:
- Validate room exists and has free slot.
- Attach guest uid and mark room active.
3. Both clients subscribe to `games/{gameId}` stream.
4. Moves submitted via transaction:
- Verify cell empty, game playing, and current turn matches caller.
- Apply move atomically, compute winner/draw, toggle turn.
5. Disconnects update `players.{uid}.state = disconnected` using presence handler.

## Random Matchmaking Flow

1. User enters queue: write `matchmakingQueue/{uid}`.
2. Client tries pairing:
- Query earliest waiting candidate excluding self.
- Acquire lock with transaction in `matchmakingLocks/{candidateUid}`.
- If lock succeeds, create `games/{gameId}` and remove both queue entries.
3. If no candidate found, remain searching and listen.
4. On match found, navigate both players to game screen using created `gameId`.

Notes:

- In production, consider Cloud Functions as authoritative matcher for stronger anti-cheat and fair queueing.
- Client-side transactional lock is acceptable for lightweight MVP/phase-1.

---

## 6) Real-time Sync Strategy

Low-latency guarantees:

- Use `onValue` stream subscription on game node (`games/{gameId}`).
- Keep payload minimal (single game document).
- Use optimistic local UI for tapped cell, then reconcile from stream snapshot.
- Resolve conflicts through server transaction as source of truth.

Move write path:

1. Player taps cell.
2. BLoC emits `moveSubmitting`.
3. Repository executes RTDB transaction on `games/{gameId}`.
4. If accepted, stream pushes updated board to both clients in milliseconds.
5. If rejected (stale turn, occupied cell), BLoC emits recoverable error state.

Reconnect handling:

- App foreground/resume re-subscribes to active game stream.
- Presence toggled via `.info/connected` and `onDisconnect().set(...)`.
- If player drops, opponent sees `disconnected`; if return within timeout, continue same game.

---

## 7) BLoC/Cubit Design

## OnlineGameEvent (sample)

```dart
sealed class OnlineGameEvent {}
class ObserveGameStarted extends OnlineGameEvent { final String gameId; ObserveGameStarted(this.gameId); }
class CellTapped extends OnlineGameEvent { final int index; CellTapped(this.index); }
class RematchRequested extends OnlineGameEvent {}
class NetworkChanged extends OnlineGameEvent { final bool connected; NetworkChanged(this.connected); }
```

## OnlineGameState (sample)

```dart
class OnlineGameState {
  final Game? game;
  final bool isLoading;
  final bool isSubmittingMove;
  final String? errorMessage;
  final bool showReconnectBanner;

  const OnlineGameState({
    this.game,
    this.isLoading = false,
    this.isSubmittingMove = false,
    this.errorMessage,
    this.showReconnectBanner = false,
  });

  OnlineGameState copyWith({
    Game? game,
    bool? isLoading,
    bool? isSubmittingMove,
    String? errorMessage,
    bool? showReconnectBanner,
  }) => OnlineGameState(
        game: game ?? this.game,
        isLoading: isLoading ?? this.isLoading,
        isSubmittingMove: isSubmittingMove ?? this.isSubmittingMove,
        errorMessage: errorMessage,
        showReconnectBanner: showReconnectBanner ?? this.showReconnectBanner,
      );
}
```

## OnlineGameBloc (core handling snippet)

```dart
class OnlineGameBloc extends Bloc<OnlineGameEvent, OnlineGameState> {
  final ObserveGameUseCase observeGame;
  final SubmitMoveUseCase submitMove;
  StreamSubscription<Game>? _sub;

  OnlineGameBloc(this.observeGame, this.submitMove) : super(const OnlineGameState()) {
    on<ObserveGameStarted>(_onObserveStarted);
    on<CellTapped>(_onCellTapped);
  }

  Future<void> _onObserveStarted(
    ObserveGameStarted event,
    Emitter<OnlineGameState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    await _sub?.cancel();
    _sub = observeGame(event.gameId).listen(
      (game) => emit(state.copyWith(game: game, isLoading: false)),
      onError: (_) => emit(state.copyWith(
        isLoading: false,
        errorMessage: "Live sync failed. Retrying...",
      )),
    );
  }

  Future<void> _onCellTapped(CellTapped event, Emitter<OnlineGameState> emit) async {
    final current = state.game;
    if (current == null || current.status != GameStatus.playing) return;
    emit(state.copyWith(isSubmittingMove: true, errorMessage: null));
    final result = await submitMove(SubmitMoveParams(gameId: current.id, index: event.index));
    result.fold(
      (failure) => emit(state.copyWith(
        isSubmittingMove: false,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(isSubmittingMove: false)),
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
```

---

## 8) Presentation UI Snippet (Game Board)

```dart
class GameBoard extends StatelessWidget {
  final List<CellValue> board;
  final ValueChanged<int> onCellTap;
  final bool enabled;

  const GameBoard({
    super.key,
    required this.board,
    required this.onCellTap,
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
            onTap: enabled && value == CellValue.empty ? () => onCellTap(index) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 140),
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
        return Text('X', key: const ValueKey('x'), style: AppTypography.symbolX);
      case CellValue.o:
        return Text('O', key: const ValueKey('o'), style: AppTypography.symbolO);
      case CellValue.empty:
        return const SizedBox.shrink();
    }
  }
}
```

---

## 9) Domain Model and Use-case Snippets

## Entity

```dart
enum CellValue { empty, x, o }
enum GameStatus { waiting, playing, finished }
enum GameResult { none, xWins, oWins, draw }

class Game {
  final String id;
  final List<CellValue> board;
  final String currentTurnUid;
  final GameStatus status;
  final GameResult result;
  final String? winnerUid;
  final int moveCount;

  const Game({
    required this.id,
    required this.board,
    required this.currentTurnUid,
    required this.status,
    required this.result,
    required this.winnerUid,
    required this.moveCount,
  });
}
```

## Win/Draw Logic Use-case

```dart
class ComputeGameResultUseCase {
  static const _wins = <List<int>>[
    [0,1,2], [3,4,5], [6,7,8],
    [0,3,6], [1,4,7], [2,5,8],
    [0,4,8], [2,4,6],
  ];

  GameResult call(List<CellValue> board) {
    for (final line in _wins) {
      final a = board[line[0]];
      if (a == CellValue.empty) continue;
      if (a == board[line[1]] && a == board[line[2]]) {
        return a == CellValue.x ? GameResult.xWins : GameResult.oWins;
      }
    }
    final hasEmpty = board.any((c) => c == CellValue.empty);
    return hasEmpty ? GameResult.none : GameResult.draw;
  }
}
```

---

## 10) Data Layer Snippet (Realtime Transaction)

```dart
Future<Either<Failure, Unit>> submitMove({
  required String gameId,
  required String uid,
  required int cellIndex,
}) async {
  final ref = _db.ref('games/$gameId');
  try {
    final tx = await ref.runTransaction((mutable) {
      final data = Map<String, dynamic>.from(mutable as Map? ?? {});
      if (data.isEmpty) return Transaction.abort();
      if (data['status'] != 'playing') return Transaction.abort();
      if (data['currentTurn'] != uid) return Transaction.abort();

      final board = List<String>.from(data['board'] as List);
      if (board[cellIndex].isNotEmpty) return Transaction.abort();

      final symbol = ((data['players'] as Map)[uid] as Map)['symbol'] as String;
      board[cellIndex] = symbol;
      data['board'] = board;
      data['moveCount'] = (data['moveCount'] as int) + 1;
      data['lastMoveAt'] = ServerValue.timestamp;

      final result = _computeResult(board);
      if (result == 'none') {
        data['currentTurn'] = _otherPlayerUid(data['players'] as Map, uid);
      } else {
        data['status'] = 'finished';
        data['result'] = result;
        data['winnerUid'] = result == 'draw' ? '' : uid;
      }

      return Transaction.success(data);
    });

    if (!tx.committed) return left(const Failure('Move rejected.'));
    return right(unit);
  } catch (_) {
    return left(const Failure('Network or sync error.'));
  }
}
```

---

## 11) Dependency Injection (GetIt)

```dart
final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Firebase
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseDatabase>(() => FirebaseDatabase.instance);

  // Data sources
  sl.registerLazySingleton<AuthDataSource>(() => FirebaseAuthDataSource(sl()));
  sl.registerLazySingleton<GameDataSource>(() => RealtimeDatabaseGameDataSource(sl()));
  sl.registerLazySingleton<MatchmakingDataSource>(() => RealtimeDatabaseMatchmakingDataSource(sl()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton<GameRepository>(() => GameRepositoryImpl(sl()));
  sl.registerLazySingleton<MatchmakingRepository>(() => MatchmakingRepositoryImpl(sl()));

  // Use-cases
  sl.registerFactory(() => ObserveGameUseCase(sl()));
  sl.registerFactory(() => SubmitMoveUseCase(sl()));
  sl.registerFactory(() => JoinQueueUseCase(sl()));

  // Presentation
  sl.registerFactory(() => AuthCubit(sl()));
  sl.registerFactory(() => LocalGameCubit(ComputeGameResultUseCase()));
  sl.registerFactory(() => OnlineGameBloc(sl(), sl()));
  sl.registerFactory(() => MatchmakingCubit(sl(), sl()));
}
```

---

## 12) UI/UX and Design System

Design goals:

- Minimal but expressive competitive-game style
- Clear turn ownership and game status visibility
- Motion that informs state changes (not decorative only)

Design system tokens:

- Colors:
  - `bgPrimary: #0D1B2A`
  - `bgSecondary: #1B263B`
  - `accentX: #E63946`
  - `accentO: #4CC9F0`
  - `success: #2ECC71`
  - `warning: #F4A261`
- Typography:
  - Headline: `Space Grotesk` semibold
  - Body: `Inter` regular/medium
- Spacing scale: `4, 8, 12, 16, 20, 24, 32`
- Radius: `12` cards, `20` modals
- Elevation: soft shadows + subtle border glow for active player

Recommended interactions:

- Cell tap: quick scale-in symbol animation (`120-160ms`)
- Turn switch: animated player indicator shift
- Win line: draw animated stroke across winning triplet
- Connection drops: top banner with retry pulse icon

Responsive:

- Board uses square constraints with max width (`420`)
- Layout adapts to phone/tablet using `LayoutBuilder`
- Action buttons collapse to full-width on narrow screens

---

## 13) Error and Network Handling

Failure categories:

- Auth failure (guest/provider sign-in failed)
- Room errors (invalid code, full room, expired room)
- Gameplay conflicts (out-of-turn, occupied cell)
- Network/connectivity loss

Patterns:

- Domain returns `Either<Failure, T>`
- User-friendly messages mapped in presentation layer
- Retry actions for recoverable operations
- Silent auto-reconnect for game stream

Disconnected behavior:

- Mark player disconnected through presence
- Opponent sees status and can wait/exit
- Optional timeout (e.g., 60s) to auto-end abandoned match

---

## 14) Security and Rules (High-Level)

- Only authenticated users (anonymous included) can read/write game data
- Only participants (`uid in game.players`) can write moves
- Move writes allowed only if:
  - game status is `playing`
  - caller uid equals `currentTurn`
  - selected cell is empty
- Matchmaking queue write only to own uid node
- Deny direct writes to protected fields (`winnerUid`, `result`) except through transaction-valid paths

---

## 15) Testing Strategy

Unit tests:

- Win/draw logic exhaustive line cases
- Turn-switch and invalid move handling
- Room code generation collisions

BLoC tests:

- `OnlineGameBloc`: stream update -> state mapping
- submit move success/failure transitions
- disconnect/reconnect banner behavior

Integration tests:

- Two simulated clients perform synchronized game
- Private room create/join lifecycle
- Matchmaking queue pair and auto-navigation

---

## 16) Key SOLID Decisions

- Single Responsibility: use-cases isolate one business action each
- Open/Closed: repository contracts let data source change without presentation/domain edits
- Liskov: entity abstractions and failure contracts remain substitutable
- Interface Segregation: smaller repositories (`AuthRepository`, `GameRepository`, `MatchmakingRepository`) avoid broad interfaces
- Dependency Inversion: presentation/domain depend on abstractions, concrete Firebase code only in data layer

---

## 17) End-to-End Layer Interaction Example (Online Move)

1. UI tap in `OnlineGamePage`.
2. `OnlineGameBloc` receives `CellTapped`.
3. Bloc calls `SubmitMoveUseCase`.
4. Use-case calls `GameRepository.submitMove`.
5. Repository delegates to RTDB datasource transaction.
6. RTDB commits and emits new snapshot.
7. `ObserveGameUseCase` stream receives update.
8. Bloc emits updated `OnlineGameState`.
9. UI rebuilds board and status with animation.

---

## 18) Implementation Notes for Production Hardening

- Add Cloud Functions matcher once concurrent users scale.
- Add analytics events (`match_started`, `move_submitted`, `disconnect_detected`).
- Add anti-abuse protections (queue rate limits, room creation throttle).
- Add versioned game schema field for safe migrations.
- Add crash reporting and log breadcrumbs around stream failures.

---

## 19) Minimal `main.dart` Composition Example

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await configureDependencies();
  runApp(const TicTacToeApp());
}
```

---

This blueprint is designed to be implemented incrementally:

1. Local mode (pure domain + UI)
2. Private rooms and realtime sync
3. Matchmaking and presence
4. Rematch and profile polish
