import '../../domain/entities/player_identity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  @override
  PlayerIdentity? currentUser() => dataSource.currentUser();

  @override
  Stream<PlayerIdentity?> observeAuth() => dataSource.observeAuth();

  @override
  Future<PlayerIdentity> signInGuest() => dataSource.signInGuest();
}
