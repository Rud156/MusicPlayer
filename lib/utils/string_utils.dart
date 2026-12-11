extension StringExtensions on String {
  String truncate(int maxLength) {
    if (length <= 3 || length <= maxLength) {
      return this;
    }
    return "${substring(0, maxLength - 3)}...";
  }
}

extension StringIfExtensions on String? {
  bool isNullOrEmpty() {
    if (this == null) {
      return true;
    }

    return this!.trim().isEmpty;
  }
}
