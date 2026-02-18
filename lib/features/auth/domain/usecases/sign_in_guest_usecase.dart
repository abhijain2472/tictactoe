import '../entities/player_identity.dart';
import '../repositories/auth_repository.dart';

class SignInGuestUseCase {
  final AuthRepository repository;

  SignInGuestUseCase(this.repository);

  Future<PlayerIdentity> call() => repository.signInGuest();
}
