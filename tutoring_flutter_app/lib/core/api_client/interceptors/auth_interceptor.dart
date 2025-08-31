import 'package:dio/dio.dart';

import '../../storage/token_storage.dart';
import '../api_client.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;

  AuthInterceptor(this._tokenStorage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip auth for login and register endpoints
    if (options.path.contains('/login/') || 
        options.path.contains('/register/')) {
      return handler.next(options);
    }

    // Add access token to headers
    final accessToken = await _tokenStorage.getAccessToken();
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized - token expired
    if (err.response?.statusCode == 401) {
      // Try to refresh token
      final refreshToken = await _tokenStorage.getRefreshToken();
      
      if (refreshToken != null) {
        try {
          // Attempt to refresh the access token
          final dio = Dio(BaseOptions(baseUrl: ApiClient.baseUrl));
          final response = await dio.post(
            '/api/auth/token/refresh/',
            data: {'refresh': refreshToken},
          );

          if (response.statusCode == 200) {
            final newAccessToken = response.data['access'];
            await _tokenStorage.setAccessToken(newAccessToken);

            // Retry the original request with new token
            final retryOptions = err.requestOptions;
            retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
            
            final retryResponse = await dio.request(
              retryOptions.path,
              options: Options(
                method: retryOptions.method,
                headers: retryOptions.headers,
              ),
              data: retryOptions.data,
              queryParameters: retryOptions.queryParameters,
            );

            return handler.resolve(retryResponse);
          }
        } catch (refreshError) {
          // Refresh failed, clear tokens
          await _tokenStorage.clearTokens();
        }
      }
      
      // If refresh fails or no refresh token, clear tokens
      await _tokenStorage.clearTokens();
    }

    handler.next(err);
  }
}
