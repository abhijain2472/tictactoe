import 'package:flutter/material.dart';

import '../../features/game/presentation/pages/local_game_page.dart';
import '../../features/game/presentation/pages/online_game_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/matchmaking/presentation/pages/matchmaking_page.dart';
import '../../features/rooms/presentation/pages/private_room_page.dart';

class AppRouter {
  static const home = '/';
  static const local = '/local';
  static const privateRoom = '/private-room';
  static const matchmaking = '/matchmaking';
  static const onlineGame = '/online-game';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case local:
        return MaterialPageRoute(builder: (_) => const LocalGamePage());
      case privateRoom:
        return MaterialPageRoute(builder: (_) => const PrivateRoomPage());
      case matchmaking:
        return MaterialPageRoute(builder: (_) => const MatchmakingPage());
      case onlineGame:
        final gameId = settings.arguments as String;
        return MaterialPageRoute(
            builder: (_) => OnlineGamePage(gameId: gameId));
      default:
        return MaterialPageRoute(builder: (_) => const HomePage());
    }
  }
}
