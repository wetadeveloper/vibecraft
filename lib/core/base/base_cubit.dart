import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/error_handler.dart';
import '../error/failures.dart';
import '../utils/app_logger.dart';
import '../utils/result.dart';
import 'base_state.dart';

/// Base Cubit — all feature Cubits should extend this.
///
/// Provides:
/// - **Safe emit**: prevents crash when emitting on a closed Cubit.
/// - **[execute]**: auto loading → success / error state transitions.
/// - **[executeResult]**: same as execute but works with [Result].
/// - **Logging helpers**: logError / logInfo for tagged debug output.
///
/// Usage:
/// ```dart
/// class UserCubit extends BaseCubit<BaseState> {
///   final GetUserUseCase _getUser;
///   UserCubit(this._getUser) : super(const BaseInitial());
///
///   Future<void> fetchUser(String id) => execute(
///     () => _getUser(id),
///     onLoading: () => const BaseLoading(),
///     onSuccess: (user) => BaseSuccess(user),
///     onFailure: (msg) => BaseError(msg),
///   );
/// }
/// ```
abstract class BaseCubit<State> extends Cubit<State> {
  BaseCubit(super.initialState);

  String get _tag => runtimeType.toString();

  /// Safe emit: does nothing when the Cubit is already closed.
  @override
  void emit(State state) {
    if (isClosed) return;
    super.emit(state);
  }

  /// Runs [task] with automatic loading → success / error state transitions.
  Future<void> execute<T>(
    Future<T> Function() task, {
    required State Function() onLoading,
    required State Function(T data) onSuccess,
    required State Function(String message) onFailure,
  }) async {
    emit(onLoading());
    try {
      final result = await task();
      emit(onSuccess(result));
    } on Failure catch (f) {
      logError('execute', f.message);
      emit(onFailure(f.message));
    } catch (e, st) {
      logError('execute', e, st);
      emit(onFailure(e.toString()));
    }
  }

  /// Same as [execute] but for repository methods that return [Result<T>].
  Future<void> executeResult<T>(
    Future<Result<T>> Function() task, {
    required State Function() onLoading,
    required State Function(T data) onSuccess,
    required State Function(String message) onFailure,
  }) async {
    emit(onLoading());
    try {
      final result = await task();
      result.fold(
        onSuccess: (data) => emit(onSuccess(data)),
        onError: (failure) {
          logError('executeResult', failure.message);
          emit(onFailure(failure.message));
        },
      );
    } catch (e, st) {
      logError('executeResult', e, st);
      emit(onFailure(e.toString()));
    }
  }

  /// Quick helper for the common BaseState pattern.
  /// Uses [BaseLoading], [BaseSuccess], [BaseError] automatically.
  Future<void> run<T>(Future<Result<T>> Function() task) async {
    if (state is! BaseState) return;
    await executeResult<T>(
      task,
      onLoading: () => const BaseLoading() as State,
      onSuccess: (data) => BaseSuccess<T>(data) as State,
      onFailure: (msg) => BaseError(
        msg,
        isNetworkError: ErrorHandler.isNetworkError(msg),
      ) as State,
    );
  }

  /// Log an error (debug only).
  void logError(String method, Object error, [StackTrace? st]) {
    AppLogger.error(_tag, method, error, st);
  }

  /// Log an info message (debug only).
  void logInfo(String method, String message) {
    AppLogger.info(_tag, '$method — $message');
  }
}
