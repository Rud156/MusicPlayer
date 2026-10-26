class NavService {
  // Singleton
  static NavService? _instance;

  // Private Constructor
  NavService._();

  // Factory Constructor
  factory NavService() {
    _instance ??= NavService._();
    return _instance!;
  }


}
