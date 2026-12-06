import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../view_models/about_view_model.dart';

class AppColors {
  static const warmWhite = Color(0xFFFAF9F5);
}

class AppTextStyles {
  static TextStyle? title(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall
          ?.copyWith(fontWeight: FontWeight.bold);
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const routeName = '/my/about';

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'Manrope'),
      ),
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: AppColors.warmWhite,
            appBar: AppBar(
              backgroundColor: AppColors.warmWhite,
              centerTitle: true,
              leading: const BackButton(),
              title: const Text('앱 정보'),
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: Image.asset('assets/icon/app_icon.png', width: 144),
                  ),
                  Text(
                    'MovieLog',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title(context),
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<PackageInfo>(
                    future: context.watch<AboutViewModel>().packageInfo,
                    builder: (context, snapshot) {
                      final info = snapshot.data;
                      return Text(
                        info != null
                            ? '버전 ${info.version} (${info.buildNumber})'
                            : snapshot.hasError
                            ? '버전을 확인할 수 없습니다.'
                            : '버전 확인 중',
                        textAlign: TextAlign.center,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          SvgPicture.asset(
                            'assets/images/tmdb.svg',
                            width: 72,
                            semanticsLabel: 'TMDB',
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'This product uses the TMDB API but is not endorsed or certified by TMDB.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
