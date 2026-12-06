import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

const _baseUrl = String.fromEnvironment(
  'MOVIELOG_BASE_URL',
  defaultValue: 'https://workbook.devnoco.com',
);

BaseOptions _options() => BaseOptions(
  baseUrl: _baseUrl,
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 10),
);
Dio createMovieLogClient() => Dio(_options());
Dio createAuthMovieLogClient(TokenStorage storage) =>
    Dio(_options())
      ..interceptors.add(AuthInterceptor(storage, Uri.parse(_baseUrl)));
