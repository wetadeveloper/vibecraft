import '../error/failures.dart';

/// Result type — represents the outcome of an operation.
/// Either [Success] with data or [Error] with a [Failure].
///
/// Usage:
/// ```dart
/// final result = await repository.fetchUser(id);
/// result.fold(
///   onSuccess: (user) => emit(UserLoaded(user)),
///   onError: (failure) => emit(UserError(failure.message)),
/// );
/// ```
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Error<T> extends Result<T> {
  final Failure failure;
  const Error(this.failure);
}

extension ResultExtension<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isError => this is Error<T>;

  T? get data => isSuccess ? (this as Success<T>).data : null;
  Failure? get failure => isError ? (this as Error<T>).failure : null;

  Result<T> onSuccess(void Function(T data) action) {
    if (isSuccess) action((this as Success<T>).data);
    return this;
  }

  Result<T> onError(void Function(Failure failure) action) {
    if (isError) action((this as Error<T>).failure);
    return this;
  }

  Result<R> map<R>(R Function(T data) transform) {
    if (isSuccess) {
      try {
        return Success(transform((this as Success<T>).data));
      } catch (e) {
        return Error(ServerFailure(message: e.toString()));
      }
    }
    return Error((this as Error<T>).failure);
  }

  R fold<R>({
    required R Function(Failure failure) onError,
    required R Function(T data) onSuccess,
  }) {
    if (isSuccess) return onSuccess((this as Success<T>).data);
    return onError((this as Error<T>).failure);
  }
}
