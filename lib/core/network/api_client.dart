import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

/// Thin wrapper around [Dio] preconfigured with the RAWG base URL and the
/// `key` query parameter every request needs. Kept as its own class (rather
/// than instantiating Dio inline in the data source) so it can be swapped
/// or mocked independently, and so retry/interceptor/logging logic has a
/// single home.
class ApiClient {
  final Dio dio;

  ApiClient({Dio? dio})
      : dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                queryParameters: {'key': ApiConstants.apiKey},
              ),
            );

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return dio.get(path, queryParameters: queryParameters);
  }
}
