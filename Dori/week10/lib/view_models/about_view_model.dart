import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutViewModel extends ChangeNotifier {
  final Future<PackageInfo> packageInfo = PackageInfo.fromPlatform();
}
