import 'dart:convert';
import 'dart:math';

final class CommonUtils {
  static String generateUid() {
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}
