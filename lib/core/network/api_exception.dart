import 'dart:convert';
import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  factory ApiException.fromDioException(DioException e) {
    dynamic rawData = e.response?.data;
    if (rawData is String && rawData.trim().isNotEmpty) {
      try {
        rawData = jsonDecode(rawData);
      } catch (_) {}
    }

    if (rawData is Map) {
      if (rawData['errors'] is List && (rawData['errors'] as List).isNotEmpty) {
        final firstError = (rawData['errors'] as List)[0];
        if (firstError is Map && firstError['detail'] != null) {
          final detail = firstError['detail'].toString().trim();
          if (detail.isNotEmpty) {
            return ApiException(detail);
          }
        }
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException("No internet connection");
      default:
        if (e.response == null) {
          return const ApiException("No internet connection");
        }
        return ApiException("Request failed with status ${e.response?.statusCode ?? 'unknown'}.");
    }
  }

  @override
  String toString() => message;
}
