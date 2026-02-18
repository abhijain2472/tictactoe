import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/player_identity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthState extends Equatable {
  final PlayerIdentity? user;
  final bool loading;
  final String? error;

  const AuthState({
    this.user,
    this.loading = false,
    this.error,
  });

  AuthState copyWith({
    PlayerIdentity? user,
    bool? loading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [user, loading, error];
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;
  StreamSubscription<PlayerIdentity?>? _sub;

  AuthCubit(this.repository) : super(const AuthState(loading: true)) {
    _sub = repository.observeAuth().listen((user) {
      emit(state.copyWith(user: user, loading: false, error: null));
    });
  }

  Future<void> ensureGuestSignedIn() async {
    if (state.user != null) {
      return;
    }
    try {
      emit(state.copyWith(loading: true, error: null));
      final user = await repository.signInGuest();
      emit(state.copyWith(user: user, loading: false, error: null));
    } catch (_) {
      emit(state.copyWith(loading: false, error: 'Failed to sign in as guest'));
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
