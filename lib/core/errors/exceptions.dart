library;

import 'package:dio/dio.dart';
import 'error_model.dart';
import 'failure.dart';

/// Exception thrown when a server-side error occurs.
class ServerException implements Exception {
  final ErrorModel errorModel;
  ServerException(this.errorModel);
}

/// Turns a DioException into a [ServerException] with a message and a type.
Never handleDioException(DioException e) {
  final (message, type) = switch (e.type) {
    DioExceptionType.connectionError => (
      'No internet connection',
      FailureType.noInternet,
    ),
    DioExceptionType.connectionTimeout => (
      'Connection timeout',
      FailureType.timeout,
    ),
    DioExceptionType.receiveTimeout => ('Receive timeout', FailureType.timeout),
    DioExceptionType.sendTimeout => ('Send timeout', FailureType.timeout),
    DioExceptionType.badCertificate => ('Bad certificate', FailureType.server),
    DioExceptionType.cancel => ('Request cancelled', FailureType.server),
    DioExceptionType.badResponse => ('Server error', FailureType.server),
    DioExceptionType.unknown || DioExceptionType.transformTimeout => (
      'Something went wrong',
      FailureType.unexpected,
    ),
  };

  // The server's own reason replaces [message] when the answer has one.
  throw ServerException(
    ErrorModel.fromResponse(
      e.response?.data,
      status: e.response?.statusCode ?? 500,
      fallbackMessage: message,
      type: type,
    ),
  );
}
