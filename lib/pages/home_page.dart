import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../services/favourites_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AnimeService _animeService = AnimeService();
  final FavouritesService _favouritesService = FavouritesService();

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<Anime> _animes = [];
  Set<String> _favouriteIds = {};

  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  bool _hasNextPage = true;
  int _offset = 0;
  int? _metaCount;
  static const int _limit = 20;

  String? _filterStatus;
  String _searchQuery = '';
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    debugPrint("Home: initState");
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadNextPage();
    }
  }

  Future<void> _loadInitialData() async {
    final currentRequestId = ++_requestId;
    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
      _offset = 0;
      _hasNextPage = true;
    });

    try {
      final favsFuture = _favouritesService.getFavouriteIds();
      final animeFuture = _animeService.getAnimeList(
        offset: 0,
        limit: _limit,
        filterStatus: _filterStatus,
        searchQuery: _searchQuery,
      );

      final favs = await favsFuture;
      final response = await animeFuture;

      if (!mounted || currentRequestId != _requestId) return;

      setState(() {
        _favouriteIds = favs.toSet();
        _animes = response.animes;
        _hasNextPage = response.nextLink != null;
        _metaCount = response.metaCount;
        _offset = response.animes.length;
        _isInitialLoading = false;
      });
    } catch (e) {
      if (!mounted || currentRequestId != _requestId) return;

      setState(() {
        _errorMessage = e.toString();
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || !_hasNextPage || _isInitialLoading || _errorMessage != null) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await _animeService.getAnimeList(
        offset: _offset,
        limit: _limit,
        filterStatus: _filterStatus,
        searchQuery: _searchQuery,
      );

      if (!mounted) return;

      setState(() {
        _animes.addAll(response.animes);
        _hasNextPage = response.nextLink != null;
        _metaCount = response.metaCount;
        _offset += response.animes.length;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingMore = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _toggleFavourite(String animeId) async {
    await _favouritesService.toggleFavourite(animeId);
    final favs = await _favouritesService.getFavouriteIds();

    if (!mounted) return;

    setState(() {
      _favouriteIds = favs.toSet();
    });
  }

  Future<void> _navigateToFav() async {
    Navigator.of(context).pop(); // Close drawer
    await context.push('/fav');
    if (!mounted) return;
    final favs = await _favouritesService.getFavouriteIds();
    if (!mounted) return;
    setState(() {
      _favouriteIds = favs.toSet();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.trim();
    });
    _loadInitialData();
  }

  void _toggleFilter(String? newStatus) {
    if (_filterStatus == newStatus) return;
    setState(() {
      _filterStatus = newStatus;
    });
    _loadInitialData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_filterStatus == 'upcoming' ? 'Upcoming Anime' : 'Kitsu Anime'),
        actions: [
          PopupMenuButton<String?>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter Status',
            onSelected: _toggleFilter,
            itemBuilder: (context) => [
              PopupMenuItem<String?>(
                value: null,
                child: Row(
                  children: [
                    if (_filterStatus == null)
                      const Icon(Icons.check, size: 18, color: Colors.blue)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    const Text('All Anime'),
                  ],
                ),
              ),
              PopupMenuItem<String?>(
                value: 'upcoming',
                child: Row(
                  children: [
                    if (_filterStatus == 'upcoming')
                      const Icon(Icons.check, size: 18, color: Colors.blue)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    const Text('Upcoming Anime'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: AppDrawer(
        currentRoute: '/home',
        onNavigateToFav: _navigateToFav,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              ),
              onChanged: (value) {
                _onSearchChanged(value);
              },
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) {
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
                onPressed: _loadInitialData,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_animes.isEmpty || _metaCount == 0) {
      final emptyText = _searchQuery.isNotEmpty
          ? 'No results for "$_searchQuery"'
          : 'No anime found.';

      return RefreshIndicator(
        onRefresh: _loadInitialData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Text(
                emptyText,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInitialData,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(8.0),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final anime = _animes[index];
                  final isFav = _favouriteIds.contains(anime.id);
                  return AnimeCard(
                    anime: anime,
                    isFavourite: isFav,
                    onToggleFavourite: () => _toggleFavourite(anime.id),
                  );
                },
                childCount: _animes.length,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
            ),
          ),
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
