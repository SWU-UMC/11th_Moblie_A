import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutViewModel extends ChangeNotifier {
  AboutViewModel([
    Object? unusedService,
    Future<PackageInfo> Function()? packageInfoLoader,
  ]) : _packageInfoLoader = packageInfoLoader ?? PackageInfo.fromPlatform;

  final Future<PackageInfo> Function() _packageInfoLoader;

  bool isLoading = true;
  final String appName = 'MovieLog';
  String versionText = '';
  String? errorMessage;
  bool _disposed = false;

  Future<void> load() async {
    if (_disposed) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final info = await _packageInfoLoader();
      if (_disposed) return;
      versionText = info.buildNumber.isNotEmpty
          ? '${info.version}+${info.buildNumber}'
          : info.version;
      isLoading = false;
    } catch (e, stack) {
      debugPrint('[AboutViewModel.load] $e\n$stack');
      if (_disposed) return;
      versionText = '버전 정보를 불러오지 못했어요.';
      errorMessage = e.toString();
      isLoading = false;
    }

    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> loadVersion() => load();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}