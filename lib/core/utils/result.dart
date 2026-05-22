// Result wrapper for success/failure outcomes.

import 'package:bookbuddy/core/errors/failures.dart' as errors;

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class ResultFailure<T> extends Result<T> {
  const ResultFailure(this.failure);
  final errors.Failure failure;
}
