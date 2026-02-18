import 'package:equatable/equatable.dart';

class PlayerIdentity extends Equatable {
  final String uid;
  final String displayName;
  final bool isGuest;

  const PlayerIdentity({
    required this.uid,
    required this.displayName,
    required this.isGuest,
  });

  @override
  List<Object?> get props => [uid, displayName, isGuest];
}
