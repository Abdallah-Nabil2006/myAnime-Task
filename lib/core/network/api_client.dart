import 'package:dio/dio.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() => _instance;

  final Dio dio;

  ApiClient._internal()
      : dio = Dio(
          BaseOptions(
            baseUrl: 'https://kitsu.io/api/edge',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 10),
            headers: const {
              'Accept': 'application/vnd.api+json',
              'Content-Type': 'application/vnd.api+json',
            },
          ),
        );

  ApiClient.withDio(this.dio);
}
