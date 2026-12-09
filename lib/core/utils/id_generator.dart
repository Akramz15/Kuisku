import 'dart:math';

class IdGenerator {
  IdGenerator._();

  static final Random _random = Random.secure();

  static String next(String prefix) {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final suffix = List<String>.generate(
      6,
      (_) => _random.nextInt(36).toRadixString(36),
    ).join();
    return '${prefix}_${timestamp}_$suffix';
  }
}
