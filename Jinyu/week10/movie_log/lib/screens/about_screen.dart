import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../view_models/about_view_model.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({
    super.key,
    this.viewModel,
    this.logoAsset = 'assets/logos/movielog_logo.svg',
    this.tmdbLogoAsset = 'assets/logos/tmdb_logo.png',
  });

  static const String routePath = '/my/about';

  final AboutViewModel? viewModel;
  final String logoAsset;
  final String tmdbLogoAsset;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final AboutViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? AboutViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _viewModel.load();
      }
    });
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('앱 정보'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          final versionDisplay = _viewModel.isLoading
              ? '버전 확인 중...'
              : _viewModel.versionText;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 12),
                SvgPicture.asset(
                  widget.logoAsset,
                  width: 76,
                  height: 76,
                  fit: BoxFit.contain,
                  placeholderBuilder: (_) => const SizedBox(
                    width: 76,
                    height: 76,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _viewModel.appName,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  versionDisplay,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '영화 정보 · TMDB',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Image.asset(
                            widget.tmdbLogoAsset,
                            height: 18,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Text(
                              'TMDB',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'This product uses the TMDB API but is not endorsed or certified by TMDB.',
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'https://www.themoviedb.org',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '오픈소스 라이선스',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Manrope · Material Symbols'),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () {
                    showLicensePage(
                      context: context,
                      applicationName: _viewModel.appName,
                      applicationVersion: _viewModel.versionText.isNotEmpty
                          ? _viewModel.versionText
                          : null,
                    );
                  },
                  child: const Text('Flutter/패키지 라이선스 보기'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}