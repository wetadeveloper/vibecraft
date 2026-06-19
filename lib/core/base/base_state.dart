import 'package:equatable/equatable.dart';

/// Base state hierarchy for any Cubit.
/// Use these directly or extend for feature-specific states.
abstract class BaseState extends Equatable {
  const BaseState();

  @override
  List<Object?> get props => [];
}

/// Cubit has not started any operation yet.
class BaseInitial extends BaseState {
  const BaseInitial();
}

/// An operation is in progress. Optional [message] for UI feedback.
class BaseLoading extends BaseState {
  final String? message;
  const BaseLoading({this.message});

  @override
  List<Object?> get props => [message];
}

/// Operation completed successfully. Carries typed [data].
class BaseSuccess<T> extends BaseState {
  final T data;
  const BaseSuccess(this.data);

  @override
  List<Object?> get props => [data];
}

/// Operation failed. Carries error [message] and optional [isNetworkError] flag.
class BaseError extends BaseState {
  final String message;
  final bool isNetworkError;
  const BaseError(this.message, {this.isNetworkError = false});

  @override
  List<Object?> get props => [message, isNetworkError];
}
