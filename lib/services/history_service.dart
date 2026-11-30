class HistoryService {
  // Singleton
  static HistoryService? _instance;

  // Private Constructor
  HistoryService._();

  // Factory Constructor
  factory HistoryService() {
    _instance ??= HistoryService._();
    return _instance!;
  }

  void initialize() {}

  void deinitialize() {}
}
