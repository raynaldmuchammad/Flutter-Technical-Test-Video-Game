/// Centralized constants for talking to the RAWG Video Games Database API.
///
/// Docs: https://api.rawg.io/docs/
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.rawg.io/api';

  /// NOTE: In a production app this key should never be committed to source
  /// control. It should be injected at build time via `--dart-define`, e.g.
  ///
  ///   flutter run --dart-define=RAWG_API_KEY=your_key_here
  ///
  /// We fall back to the key provided in the assignment README so the app
  /// works out of the box for evaluation purposes.
  static const String apiKey = String.fromEnvironment(
    'RAWG_API_KEY',
    defaultValue: '02ef6ba5d13444ee86bad607e8bce3f4',
  );

  /// PlayStation 5 platform id on RAWG.
  static const int ps5PlatformId = 187;

  static const String gamesEndpoint = '/games';

  static String gameDetailEndpoint(int id) => '/games/$id';

  static const int defaultPageSize = 20;
}
