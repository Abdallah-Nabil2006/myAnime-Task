import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/anime.dart';

class AnimePaginatedResponse {
  final List<Anime> animes;
  final String? nextLink;
  final int? metaCount;

  const AnimePaginatedResponse({
    required this.animes,
    this.nextLink,
    this.metaCount,
  });
}

class AnimeService {
  final ApiClient _apiClient;

  AnimeService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<AnimePaginatedResponse> getAnimeList({
    int offset = 0,
    int limit = 20,
    String? filterStatus,
    String? searchQuery,
    String? filterId,
  }) async {
    try {
      final Map<String, dynamic> queryParameters = {
        'page[limit]': limit,
        'page[offset]': offset,
        'fields[anime]': 'canonicalTitle,slug,synopsis,averageRating,episodeCount,posterImage',
      };

      if (filterStatus != null && filterStatus.isNotEmpty) {
        queryParameters['filter[status]'] = filterStatus;
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParameters['filter[text]'] = searchQuery;
      }

      if (filterId != null && filterId.isNotEmpty) {
        queryParameters['filter[id]'] = filterId;
      }

      final response = await _apiClient.dio.get(
        '/anime',
        queryParameters: queryParameters,
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException("Invalid response format from server.");
      }

      final rawList = data['data'];
      final animes = Anime.fromJsonList(rawList);

      String? nextLink;
      if (data['links'] is Map) {
        nextLink = data['links']['next']?.toString();
      }

      int? metaCount;
      if (data['meta'] is Map && data['meta']['count'] != null) {
        metaCount = int.tryParse(data['meta']['count'].toString());
      }

      return AnimePaginatedResponse(
        animes: animes,
        nextLink: nextLink,
        metaCount: metaCount,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("An unexpected error occurred: ${e.toString()}");
    }
  }
}
