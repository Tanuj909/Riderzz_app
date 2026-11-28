import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.cancel:
        return ApiException("Request to API server was cancelled");
      case DioExceptionType.connectionTimeout:
        return ApiException("Connection timeout with API server");
      case DioExceptionType.receiveTimeout:
        return ApiException("Receive timeout in connection with API server");
      case DioExceptionType.sendTimeout:
        return ApiException("Send timeout in connection with API server");
      case DioExceptionType.connectionError:
        if (dioError.error is SocketException) {
          return ApiException("No Internet connection");
        }
        return ApiException("Connection error with API server");
      case DioExceptionType.badCertificate:
        return ApiException("Bad certificate");
      case DioExceptionType.badResponse:
        return ApiException._handleError(
          dioError.response?.statusCode,
          dioError.response?.data,
        );
      case DioExceptionType.unknown:
        if (dioError.error is SocketException) {
          return ApiException("No Internet connection");
        }
        return ApiException("Unexpected error occurred");
    }
  }

  static ApiException _handleError(int? statusCode, dynamic data) {
    // 1. Specifically handle HTTP 413 or entity too large
    if (statusCode == 413) {
      return ApiException(
        "Image size must not exceed 1 MB",
        statusCode: statusCode,
      );
    }

    String message = "Something went wrong";
    if (data != null) {
      if (data is Map) {
        if (data['message'] != null && data['message'].toString().trim().isNotEmpty) {
          message = data['message'].toString().trim();
        } else if (data['error'] != null && data['error'].toString().trim().isNotEmpty) {
          message = data['error'].toString().trim();
        } else if (data['msg'] != null && data['msg'].toString().trim().isNotEmpty) {
          message = data['msg'].toString().trim();
        }
      } else if (data is String && data.trim().isNotEmpty) {
        final trimmed = data.trim();
        // Check if server/nginx returned HTML page (e.g. 413 Request Entity Too Large or 502/504)
        if (trimmed.startsWith('<') ||
            trimmed.contains('<html') ||
            trimmed.contains('413 Request Entity Too Large') ||
            trimmed.contains('Entity Too Large')) {
          if (statusCode == 413 ||
              trimmed.contains('413') ||
              trimmed.toLowerCase().contains('too large')) {
            return ApiException(
              "Image size must not exceed 1 MB",
              statusCode: statusCode ?? 413,
            );
          }
          // Generic HTML error page fallback
          message = statusCode == 400
              ? 'Bad request'
              : statusCode == 502
                  ? 'Bad gateway'
                  : statusCode == 503
                      ? 'Service unavailable'
                      : statusCode == 500
                          ? 'Internal server error'
                          : 'Server error occurred';
        } else {
          try {
            final decoded = jsonDecode(trimmed);
            if (decoded is Map) {
              if (decoded['message'] != null && decoded['message'].toString().trim().isNotEmpty) {
                message = decoded['message'].toString().trim();
              } else if (decoded['error'] != null && decoded['error'].toString().trim().isNotEmpty) {
                message = decoded['error'].toString().trim();
              } else if (decoded['msg'] != null && decoded['msg'].toString().trim().isNotEmpty) {
                message = decoded['msg'].toString().trim();
              }
            } else {
              message = trimmed;
            }
          } catch (_) {
            message = trimmed;
          }
        }
      }
    }

    if (message.isNotEmpty && message != "Something went wrong") {
      return ApiException(message, statusCode: statusCode);
    }

    switch (statusCode) {
      case 400:
        return ApiException('Bad request', statusCode: statusCode);
      case 401:
        return ApiException('Unauthorized', statusCode: statusCode);
      case 403:
        return ApiException('Forbidden', statusCode: statusCode);
      case 404:
        return ApiException('Not found', statusCode: statusCode);
      case 409:
        return ApiException('Conflict', statusCode: statusCode);
      case 413:
        return ApiException('Image size must not exceed 1 MB', statusCode: statusCode);
      case 422:
        return ApiException('Unprocessable Entity', statusCode: statusCode);
      case 500:
        return ApiException('Internal server error', statusCode: statusCode);
      case 502:
        return ApiException('Bad gateway', statusCode: statusCode);
      case 503:
        return ApiException('Service unavailable', statusCode: statusCode);
      default:
        return ApiException(message, statusCode: statusCode);
    }
  }

  @override
  String toString() => message;
}
