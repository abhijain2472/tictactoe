import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/player_identity.dart';

class FirebaseAuthDataSource {
  final FirebaseAuth auth;

  FirebaseAuthDataSource(this.auth);

  Stream<PlayerIdentity?> observeAuth() {
    return auth.authStateChanges().map(_fromUser);
  }

  Future<PlayerIdentity> signInGuest() async {
    final cred = await auth.signInAnonymously();
    final user = cred.user;
    if (user == null) {
      throw StateError('Guest sign-in returned null user');
    }
    return _fromUser(user)!;
  }

  PlayerIdentity? currentUser() => _fromUser(auth.currentUser);

  PlayerIdentity? _fromUser(User? user) {
    if (user == null) {
      return null;
    }
    return PlayerIdentity(
      uid: user.uid,
      displayName: user.displayName ?? 'Guest-${user.uid.substring(0, 5)}',
      isGuest: user.isAnonymous,
    );
  }
}
