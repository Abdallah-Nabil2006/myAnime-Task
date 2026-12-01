class Anime {
  final String id;
  final String title;
  final String synopsis;
  final String averageRating;
  final int? episodeCount;
  final String? posterImage;

  const Anime({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.averageRating,
    this.episodeCount,
    this.posterImage,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    final String id = json['id']?.toString() ?? '';
    final rawAttributes = json['attributes'];
    final Map<String, dynamic> attributes =
        rawAttributes is Map<String, dynamic> ? rawAttributes : {};

    String title = 'Unknown';
    final canonicalTitle = attributes['canonicalTitle']?.toString().trim();
    final slug = attributes['slug']?.toString().trim();
    if (canonicalTitle != null && canonicalTitle.isNotEmpty) {
      title = canonicalTitle;
    } else if (slug != null && slug.isNotEmpty) {
      title = slug;
    }

    String synopsis = 'No description';
    final rawSynopsis = attributes['synopsis']?.toString().trim();
    if (rawSynopsis != null && rawSynopsis.isNotEmpty) {
      synopsis = rawSynopsis;
    }

    String averageRating = 'N/A';
    final rawRating = attributes['averageRating']?.toString().trim();
    if (rawRating != null && rawRating.isNotEmpty) {
      averageRating = rawRating;
    }

    int? episodeCount;
    final rawCount = attributes['episodeCount'];
    if (rawCount != null) {
      if (rawCount is int) {
        episodeCount = rawCount;
      } else if (rawCount is num) {
        episodeCount = rawCount.toInt();
      } else {
        episodeCount = int.tryParse(rawCount.toString());
      }
    }

    String? posterImage;
    final rawPoster = attributes['posterImage'];
    if (rawPoster is Map<String, dynamic>) {
      posterImage = rawPoster['medium']?.toString() ??
          rawPoster['original']?.toString() ??
          rawPoster['small']?.toString() ??
          rawPoster['large']?.toString() ??
          rawPoster['tiny']?.toString();
    } else if (rawPoster is String && rawPoster.isNotEmpty) {
      posterImage = rawPoster;
    }

    return Anime(
      id: id,
      title: title,
      synopsis: synopsis,
      averageRating: averageRating,
      episodeCount: episodeCount,
      posterImage: posterImage,
    );
  }

  static List<Anime> fromJsonList(dynamic jsonList) {
    if (jsonList is! List) return [];
    final List<Anime> result = [];
    for (final item in jsonList) {
      try {
        if (item is Map<String, dynamic>) {
          result.add(Anime.fromJson(item));
        }
      } catch (_) {
        // Skip malformed item
      }
    }
    return result;
  }
}
