import 'package:flutter/material.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../services/favourites_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/app_drawer.dart';

class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  final AnimeService _animeService = AnimeService();
  final FavouritesService _favouritesService = FavouritesService();
  final ScrollController _scrollController = ScrollController();

  List<Anime> _favouriteAnimes = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadFavourites() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final favIds = await _favouritesService.getFavouriteIds();

      if (!mounted) return;

      if (favIds.isEmpty) {
        setState(() {
          _favouriteAnimes = [];
          _isLoading = false;
        });
        return;
      }

      final filterId = favIds.join(',');
      final response = await _animeService.getAnimeList(
        filterId: filterId,
        limit: favIds.length.clamp(1, 20),
      );

      if (!mounted) return;

      setState(() {
        _favouriteAnimes = response.animes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFavourite(String animeId) async {
    await _favouritesService.toggleFavourite(animeId);

    if (!mounted) return;

    setState(() {
      _favouriteAnimes.removeWhere((anime) => anime.id == animeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
      ),
      drawer: const AppDrawer(currentRoute: '/fav'),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadFavourites,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_favouriteAnimes.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadFavourites,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: const Center(
              child: Text(
                'No favourites yet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFavourites,
      child: GridView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(8.0),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: _favouriteAnimes.length,
        itemBuilder: (context, index) {
          final anime = _favouriteAnimes[index];
          return AnimeCard(
            anime: anime,
            isFavourite: true,
            onToggleFavourite: () => _removeFavourite(anime.id),
          );
        },
      ),
    );
  }
}
