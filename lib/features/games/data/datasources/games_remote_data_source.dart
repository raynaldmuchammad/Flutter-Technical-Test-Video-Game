import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/date_range.dart';
import '../models/game_detail_model.dart';
import '../models/game_model.dart';

abstract class GamesRemoteDataSource {
  /// Throws [ServerException] on any non-2xx response or transport error,
  /// and [ParsingException] if the payload can't be decoded.
  Future<PaginatedGamesModel> getLatestPs5Games({required int page});

  Future<GameDetailModel> getGameDetail({required int id});
}

class GamesRemoteDataSourceImpl implements GamesRemoteDataSource {
  final ApiClient apiClient;

  GamesRemoteDataSourceImpl(this.apiClient);

  @override
  Future<PaginatedGamesModel> getLatestPs5Games({required int page}) async {
    try {
      final response = await apiClient.get(
        ApiConstants.gamesEndpoint,
        queryParameters: {
          'page': page,
          'page_size': ApiConstants.defaultPageSize,
          'platforms': ApiConstants.ps5PlatformId,
          'dates': DateRange.lastYearUntilToday(),
          'ordering': '-released',
        },
      );

      if (response.statusCode == 200) {
        try {
          return PaginatedGamesModel.fromJson(response.data as Map<String, dynamic>);
        } catch (_) {
          throw const ParsingException();
        }
      }
      throw ServerException('Server responded with ${response.statusCode}');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network request failed');
    }
  }

  @override
  Future<GameDetailModel> getGameDetail({required int id}) async {
    try {
      final response = await apiClient.get(ApiConstants.gameDetailEndpoint(id));

      if (response.statusCode != 200) {
        throw ServerException('Server responded with ${response.statusCode}');
      }

      // Best-effort fetch of screenshots; the detail screen still works fine
      // without them, so failures here are swallowed rather than bubbled up.
      List<String> screenshots = const [];
      try {
        final shots = await apiClient.get('${ApiConstants.gameDetailEndpoint(id)}/screenshots');
        if (shots.statusCode == 200) {
          final results = (shots.data['results'] as List<dynamic>? ?? []);
          screenshots = results
              .whereType<Map<String, dynamic>>()
              .map((e) => e['image'] as String?)
              .whereType<String>()
              .toList();
        }
      } catch (_) {
        // ignored — non-critical
      }

      try {
        return GameDetailModel.fromJson(
          response.data as Map<String, dynamic>,
          screenshots: screenshots,
        );
      } catch (_) {
        throw const ParsingException();
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network request failed');
    }
  }
}
