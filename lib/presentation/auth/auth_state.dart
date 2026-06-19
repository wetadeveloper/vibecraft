part of 'auth_cubit.dart';

enum AuthStatus { unknown, authenticating, authenticated, error }

class AuthState extends Equatable {
  const AuthState._(this.status, [this.uid]);

  const AuthState.unknown() : this._(AuthStatus.unknown);
  const AuthState.authenticating() : this._(AuthStatus.authenticating);
  const AuthState.authenticated(String uid) : this._(AuthStatus.authenticated, uid);
  const AuthState.error() : this._(AuthStatus.error);

  final AuthStatus status;
  final String? uid;

  /// True once the session is settled either way — the splash routes on this.
  bool get isResolved =>
      status == AuthStatus.authenticated || status == AuthStatus.error;

  @override
  List<Object?> get props => [status, uid];
}
