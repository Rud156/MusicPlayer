sealed class StringUtils {
  static String truncateString(String text, int maxLength) {
    if (text.length <= maxLength) {
      return text;
    }

    return "${text.substring(0, maxLength - 3)}...";
  }
}
