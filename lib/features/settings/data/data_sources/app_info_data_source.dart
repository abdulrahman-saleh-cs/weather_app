import 'package:package_info_plus/package_info_plus.dart';

abstract class AppInfoDataSource {
  /// The version of the installed app (from `pubspec.yaml`).
  Future<String> getVersion();
}

class AppInfoDataSourceImpl implements AppInfoDataSource {
  @override
  Future<String> getVersion() async =>
      (await PackageInfo.fromPlatform()).version;
}
