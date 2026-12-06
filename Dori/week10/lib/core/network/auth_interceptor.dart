import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.storage, this.backendUri);

  final Uri backendUri;
  final TokenStorage storage;
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.uri.path;
    final protected =
        options.uri.scheme == backendUri.scheme &&
        options.uri.host == backendUri.host &&
        options.uri.port == backendUri.port &&
        (path == '/v8/members/me' ||
            path == '/v8/ratings' ||
            path.startsWith('/v8/ratings/') ||
            path == '/v8/favorites' ||
            path.startsWith('/v8/favorites/') ||
            path == '/v8/movie-records');
    options.headers.remove('Authorization');
    if (!protected) {
      handler.next(options);
      return;
    }
    try {
      final token = await storage.read();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    } catch (e) {
      handler.reject(DioException(requestOptions: options, error: e));
    }
  }
}
