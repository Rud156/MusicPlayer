import 'dart:convert';
import 'dart:math';

final class CommonUtils {
  static final Random _fastRandom = Random();

  static String generateUid() {
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  static String generateQuickId() {
    return _fastRandom.nextInt(1 << 32).toRadixString(36) + _fastRandom.nextInt(1 << 32).toRadixString(36);
  }
}
