import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// Generic contract every use case implements: given [Params], asynchronously
/// produce either a [Failure] or a [Type] result.
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Marker type for use cases that take no parameters.
class NoParams {
  const NoParams();
}
