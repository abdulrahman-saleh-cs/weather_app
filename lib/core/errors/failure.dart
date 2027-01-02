library;

import 'package:equatable/equatable.dart';

/// What went wrong. The screens choose the translated message by this, never
/// by comparing the English text.
enum FailureType { noInternet, timeout, server, unexpected }

class Failure extends Equatable {
  final FailureType type;
  final String errMessage;
  final String code;

  const Failure({
    required this.type,
    required this.errMessage,
    required this.code,
  });

  @override
  List<Object?> get props => [type, errMessage, code];
}
