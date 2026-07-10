/// Exceptions thrown by the data layer (remote data sources). These are
/// caught by the repository implementation and translated into [Failure]s
/// so the domain/presentation layers never depend on Dio or HTTP details.
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server error']);
}

class ParsingException implements Exception {
  final String message;
  const ParsingException([this.message = 'Parsing error']);
}
