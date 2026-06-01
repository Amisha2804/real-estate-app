import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../storage/local_storage.dart';

/// Builds a configured [Dio] instance with auth + refresh interceptors.
Dio buildDio(LocalStorage storage) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = storage.accessToken;
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (err, handler) async {
        // Attempt a single silent refresh on 401.
        if (err.response?.statusCode == 401 && storage.refreshToken != null) {
          try {
            final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
            final res = await refreshDio.post('/auth/refresh', data: {
              'refreshToken': storage.refreshToken,
            });
            final tokens = res.data['data']['tokens'];
            await storage.saveTokens(tokens['accessToken'], tokens['refreshToken']);

            // Replay the original request with the new token.
            final req = err.requestOptions;
            req.headers['Authorization'] = 'Bearer ${tokens['accessToken']}';
            final clone = await dio.fetch(req);
            return handler.resolve(clone);
          } catch (_) {
            await storage.clearTokens();
          }
        }
        handler.next(err);
      },
    ),
  );

  return dio;
}

final dioProvider = Provider<Dio>(
  (ref) => buildDio(ref.watch(localStorageProvider)),
);
