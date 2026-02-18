import 'dart:math';

class RoomCodeGenerator {
  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  String generate({int length = 6}) {
    final random = Random.secure();
    return List.generate(
        length, (_) => _alphabet[random.nextInt(_alphabet.length)]).join();
  }
}
