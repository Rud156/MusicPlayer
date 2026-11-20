import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:idk_some_flutter_app/utils/clock_utils.dart';

class CustomImageCacheService extends CacheManager {
  static const _Key = "_ImageCache";
  static const Duration _CacheDuration = Duration(days: ClockUtils.DaysInWeek);
  static const int _MaxCacheObjects = 200;

  // Singleton
  static CustomImageCacheService? _instance;

  // Private Constructor
  CustomImageCacheService._()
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
  factory CustomImageCacheService() {
    _instance ??= CustomImageCacheService._();
    return _instance!;
  }

  void initialize() {}

  Future<void> deinitialize() async {
    await _instance?.dispose();
  }
}
