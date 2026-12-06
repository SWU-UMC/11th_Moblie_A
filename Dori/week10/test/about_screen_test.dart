import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movielog/screens/about_screen.dart';
import 'package:movielog/view_models/about_view_model.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('About shows the installed version and TMDB attribution', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'MovieLog',
      packageName: 'kr.ac.swu.umc.movielog',
      version: '2.3.4',
      buildNumber: '56',
      buildSignature: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => AboutViewModel(),
          child: const AboutScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MovieLog'), findsOneWidget);
    expect(find.text('버전 2.3.4 (56)'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(
      find.text(
        'This product uses the TMDB API but is not endorsed or certified by TMDB.',
      ),
      findsOneWidget,
    );
  });
}
