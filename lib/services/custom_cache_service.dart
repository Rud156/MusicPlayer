import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';

class CustomCacheService extends CacheManager {
  static const _Key = "MusicPlayerCacheManager";
  static const Duration _CacheDuration = Duration(days: ClockUtils.DaysInWeek);
  static const int _MaxCacheObjects = 200;

  // Singleton
  static CustomCacheService? _instance;

  // Private Constructor
  CustomCacheService._()
    : super(
        Config(
          _Key,
          stalePeriod: _CacheDuration,
          maxNrOfCacheObjects: _MaxCacheObjects,
          repo: JsonCacheInfoRepository(databaseName: _Key),
          fileSystem: IOFileSystem(_Key),
          fileService: HttpFileService(),
        ),
      );

  // Factory Constructor
  factory CustomCacheService() {
    _instance ??= CustomCacheService._();
    return _instance!;
  }

  void initialize() {}

  void deinitialize() {}
}
