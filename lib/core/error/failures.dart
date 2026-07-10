import 'package:equatable/equatable.dart';

/// Base class for all "expected" failures the app can surface to the UI.
///
/// Using a sealed failure hierarchy (instead of throwing raw exceptions all
/// the way up to the presentation layer) keeps the domain layer agnostic of
/// *how* data was fetched (HTTP, cache, socket, etc.) while still letting the
/// UI show a meaningful, differentiated message.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Returned when the server responds with a non-2xx status code.
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong on the server.']);
}

/// Returned when the device has no internet connectivity.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

/// Returned when a response body can't be parsed into the expected model.
class ParsingFailure extends Failure {
  const ParsingFailure([super.message = 'Failed to parse server response.']);
}

/// Catch-all for anything unexpected.
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
