import 'failure.dart';

class ErrorModel {
  final FailureType type;
  final int status;
  final String errorMessage;

  ErrorModel({
    required this.status,
    required this.errorMessage,
    this.type = FailureType.server,
  });

  /// Reads an error answer of Open-Meteo: `{"error": true, "reason": "..."}`.
  ///
  /// The status is the HTTP one, as the body has none. [data] can be anything
  /// (nothing, an HTML page from a proxy...): without a usable reason,
  /// [fallbackMessage] is the message.
  factory ErrorModel.fromResponse(
    Object? data, {
    required int status,
    required String fallbackMessage,
    FailureType type = FailureType.server,
  }) {
    final reason = data is Map ? data['reason'] : null;
    return ErrorModel(
      type: type,
      status: status,
      errorMessage: reason is String && reason.trim().isNotEmpty
          ? reason
          : fallbackMessage,
    );
  }
}
