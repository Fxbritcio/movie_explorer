import 'dart:math';

import 'package:flutter/material.dart';
import '../data/movie_repository.dart';
import '../models/movie.dart';
import '../services/favorites_service.dart';
import '../widgets/movie_card.dart';
import 'movie_detail_screen.dart';

enum MovieSortOption { titleAZ, ratingDesc, yearDesc }

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MovieRepository _repository = MovieRepository();
  final FavoritesService _favoritesService = FavoritesService();
  final Random _random = Random();

  late final List<Movie> _allMovies;
  late final List<String> _genres;

  Set<String> _favoriteIds = {};
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedGenre = 'Todas';
  bool _showOnlyFavorites = false;
  double _minRating = 0.0;
  MovieSortOption _sortOption = MovieSortOption.titleAZ;

  @override
  void initState() {
    super.initState();
    _allMovies = _repository.getMovies();
    _genres = ['Todas', ..._allMovies.map((m) => m.genre).toSet()];
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final saved = await _favoritesService.loadFavorites();
    if (!mounted) return;
    setState(() => _favoriteIds = saved);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Movie> get _filteredMovies {
    final result = _allMovies.where((movie) {
      final matchesSearch = movie.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesGenre =
          _selectedGenre == 'Todas' || movie.genre == _selectedGenre;
      final matchesFavorite =
          !_showOnlyFavorites || _favoriteIds.contains(movie.id);
      final matchesRating = movie.rating >= _minRating;
      return matchesSearch && matchesGenre && matchesFavorite && matchesRating;
    }).toList();

    switch (_sortOption) {
      case MovieSortOption.titleAZ:
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case MovieSortOption.ratingDesc:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case MovieSortOption.yearDesc:
        result.sort((a, b) => b.year.compareTo(a.year));
        break;
    }

    return result;
  }

  void _toggleFavorite(String movieId) {
    setState(() {
      if (_favoriteIds.contains(movieId)) {
        _favoriteIds.remove(movieId);
      } else {
        _favoriteIds.add(movieId);
      }
    });
    _favoritesService.saveFavorites(_favoriteIds);
  }

  void _openDetail(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (context, setDetailState) {
            return MovieDetailScreen(
              movie: movie,
              isFavorite: _favoriteIds.contains(movie.id),
              onFavoriteToggle: () {
                _toggleFavorite(movie.id);
                setDetailState(() {});
              },
            );
          },
        ),
      ),
    );
  }

  void _surpriseMe() {
    final pool = _filteredMovies.isNotEmpty ? _filteredMovies : _allMovies;
    if (pool.isEmpty) return;
    final movie = pool[_random.nextInt(pool.length)];
    _openDetail(movie);
  }

  String _sortLabel(MovieSortOption option) {
    switch (option) {
      case MovieSortOption.titleAZ:
        return 'Título (A-Z)';
      case MovieSortOption.ratingDesc:
        return 'Rating (mayor a menor)';
      case MovieSortOption.yearDesc:
        return 'Año (más reciente)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final movies = _filteredMovies;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("🎬 Movie Explorer"),
        actions: [
          PopupMenuButton<MovieSortOption>(
            icon: const Icon(Icons.sort),
            tooltip: 'Ordenar por',
            initialValue: _sortOption,
            onSelected: (option) => setState(() => _sortOption = option),
            itemBuilder: (context) => MovieSortOption.values.map((option) {
              return PopupMenuItem(
                value: option,
                child: Text(_sortLabel(option)),
              );
            }).toList(),
          ),
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: widget.isDarkMode ? 'Modo claro' : 'Modo oscuro',
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: Icon(
              _showOnlyFavorites ? Icons.favorite : Icons.favorite_border,
            ),
            tooltip: 'Mostrar solo favoritas',
            onPressed: () {
              setState(() => _showOnlyFavorites = !_showOnlyFavorites);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _surpriseMe,
        icon: const Icon(Icons.casino),
        label: const Text('Sorpréndeme'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar película...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  itemCount: _genres.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final genre = _genres[index];
                    final selected = genre == _selectedGenre;
                    return ChoiceChip(
                      label: Text(genre),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedGenre = genre),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    Expanded(
                      child: Slider(
                        value: _minRating,
                        min: 0,
                        max: 5,
                        divisions: 10,
                        label: _minRating.toStringAsFixed(1),
                        onChanged: (value) =>
                            setState(() => _minRating = value),
                      ),
                    ),
                    SizedBox(
                      width: 36,
                      child: Text(
                        _minRating.toStringAsFixed(1),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: movies.isEmpty
                      ? Center(
                          key: const ValueKey('empty'),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.movie_filter,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No se encontraron películas',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          key: ValueKey(
                            '$_sortOption-$_selectedGenre-$_showOnlyFavorites-$_searchQuery-$_minRating',
                          ),
                          padding: const EdgeInsets.fromLTRB(10, 10, 10, 90),
                          itemCount: movies.length,
                          itemBuilder: (context, index) {
                            final movie = movies[index];
                            return MovieCard(
                              movie: movie,
                              isFavorite: _favoriteIds.contains(movie.id),
                              onTap: () => _openDetail(movie),
                              onFavoriteToggle: () => _toggleFavorite(movie.id),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
