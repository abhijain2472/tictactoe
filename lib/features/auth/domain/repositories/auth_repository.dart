import '../entities/player_identity.dart';

abstract class AuthRepository {
  Stream<PlayerIdentity?> observeAuth();
  Future<PlayerIdentity> signInGuest();
  PlayerIdentity? currentUser();
}
