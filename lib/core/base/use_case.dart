import '../utils/result.dart';

/// Abstract use case contract.
/// Each use case represents a single action in the domain layer.
///
/// Returns [Result<ReturnType>] — either Success or Error.
///
/// Usage:
/// ```dart
/// class GetUser extends UseCase<UserEntity, String> {
///   final UserRepository _repo;
///   GetUser(this._repo);
///
///   @override
///   Future<Result<UserEntity>> call(String userId) =>
///       _repo.getUser(userId);
/// }
/// ```
abstract class UseCase<ReturnType, Params> {
  Future<Result<ReturnType>> call(Params params);
}

/// Use when the use case takes no parameters.
class NoParams {
  const NoParams();
}
