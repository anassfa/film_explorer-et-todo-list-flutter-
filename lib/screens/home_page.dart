
import 'package:flutter/material.dart';

import '../models/movie.dart';
import '../models/user.dart';
import '../services/movie_service.dart';

import 'movie_details_page.dart';
import 'todo_page.dart';

class HomePage extends StatefulWidget {
  final User currentUser;
  final VoidCallback onLogout;

  const HomePage({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MovieService _movieService = MovieService();

  // Liste contenant tous les films chargés
  final List<Movie> _movies = [];

  // Gestion de la pagination
  int _currentPage = 1;
  bool _isLoadingMovies = true;
  bool _isLoadingMore = false;
  bool _hasMoreMovies = true;

  String? _moviesError;
  String? _loadMoreError;

  // Contrôleur du défilement
  final ScrollController _scrollController = ScrollController();

  // 0 = Films populaires
  // 1 = To-Do List
  int _selectedPage = 0;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onMoviesScroll);

    _loadInitialMovies();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Charger la première page
  Future<void> _loadInitialMovies() async {
    setState(() {
      _isLoadingMovies = true;
      _moviesError = null;
      _loadMoreError = null;
      _isLoadingMore = false;
      _hasMoreMovies = true;
      _currentPage = 1;
      _movies.clear();
    });

    try {
      final movies = await _movieService.getPopularMovies(page: 1);

      if (!mounted) return;

      setState(() {
        _movies.addAll(movies);
        _currentPage = 2;
        _hasMoreMovies = movies.isNotEmpty;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _moviesError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMovies = false;
        });
      }
    }
  }

  // Détecter l'arrivée en bas de la liste
  void _onMoviesScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadMoreMovies();
    }
  }

  // Charger les pages suivantes
  Future<void> _loadMoreMovies() async {
    if (_isLoadingMore || !_hasMoreMovies || _isLoadingMovies) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
      _loadMoreError = null;
    });

    try {
      final newMovies = await _movieService.getPopularMovies(
        page: _currentPage,
      );

      if (!mounted) return;

      setState(() {
        _movies.addAll(newMovies);

        if (newMovies.isEmpty) {
          _hasMoreMovies = false;
        } else {
          _currentPage++;
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadMoreError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  // Actualiser les films
  void _refreshMovies() {
    _loadInitialMovies();
  }

  // Déconnexion
  void _handleLogout() {
    Navigator.pop(context);
    widget.onLogout();
  }

  // Ouvrir les détails d'un film
  void _openMovieDetails(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return MovieDetailsPage(movie: movie);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10101A),

      appBar: AppBar(
        title: Text(
          _selectedPage == 0 ? 'Films populaires' : 'To-Do List',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF191929),
        foregroundColor: Colors.white,

        actions: [
          if (_selectedPage == 0)
            IconButton(
              onPressed: _refreshMovies,
              icon: const Icon(Icons.refresh),
              tooltip: 'Actualiser',
            ),
        ],
      ),

      // Menu latéral
      drawer: Drawer(
        backgroundColor: const Color(0xFF191929),

        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.deepPurple,
              ),

              accountName: Text(widget.currentUser.name),
              accountEmail: Text(widget.currentUser.email),

              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,

                child: Text(
                  widget.currentUser.getInitials(),
                  style: const TextStyle(
                    color: Colors.deepPurple,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Films populaires
            ListTile(
              leading: const Icon(
                Icons.movie,
                color: Colors.white,
              ),

              title: const Text(
                'Films populaires',
                style: TextStyle(color: Colors.white),
              ),

              selected: _selectedPage == 0,
              selectedTileColor: Colors.deepPurple.withValues(alpha: 0.3),

              onTap: () {
                setState(() {
                  _selectedPage = 0;
                });

                Navigator.pop(context);
              },
            ),

            // To-Do List
            ListTile(
              leading: const Icon(
                Icons.checklist,
                color: Colors.white,
              ),

              title: const Text(
                'To-Do List',
                style: TextStyle(color: Colors.white),
              ),

              selected: _selectedPage == 1,
              selectedTileColor: Colors.deepPurple.withValues(alpha: 0.3),

              onTap: () {
                setState(() {
                  _selectedPage = 1;
                });

                Navigator.pop(context);
              },
            ),

            const Spacer(),

            const Divider(color: Colors.white24),

            // Déconnexion
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.redAccent,
              ),

              title: const Text(
                'Déconnexion',
                style: TextStyle(
                  color: Colors.redAccent,
                ),
              ),

              onTap: _handleLogout,
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),

      // Contenu selon la rubrique sélectionnée
      body: _selectedPage == 0
          ? _buildMoviesPage()
          : const TodoPage(),
    );
  }

  // Page des films
  Widget _buildMoviesPage() {
    // Chargement initial
    if (_isLoadingMovies) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.deepPurpleAccent,
        ),
      );
    }

    // Erreur lors du chargement initial
    if (_moviesError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 60,
              ),

              const SizedBox(height: 15),

              Text(
                'Impossible de charger les films.\n$_moviesError',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _refreshMovies,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    // Aucun film
    if (_movies.isEmpty) {
      return const Center(
        child: Text(
          'Aucun film trouvé.',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInitialMovies,

      child: GridView.builder(
        controller: _scrollController,

        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(12),

        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 15,
          childAspectRatio: 0.57,
        ),

        // Une cellule supplémentaire pour le chargement
        itemCount: _movies.length + (_hasMoreMovies ? 1 : 0),

        itemBuilder: (context, index) {
          // Dernière cellule : indicateur de chargement
          if (index >= _movies.length) {
            if (_loadMoreError != null) {
              return Center(
                child: TextButton.icon(
                  onPressed: _loadMoreMovies,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              );
            }

            if (_isLoadingMore) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Colors.deepPurpleAccent,
                ),
              );
            }

            return const SizedBox();
          }

          // Afficher la carte du film
          final movie = _movies[index];

          return MovieCard(
            movie: movie,
            onTap: () => _openMovieDetails(movie),
          );
        },
      ),
    );
  }
}

// Carte de film
class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Card(
        color: const Color(0xFF202030),
        clipBehavior: Clip.antiAlias,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,

                child: movie.posterPath.isNotEmpty
                    ? Image.network(
                        movie.fullPosterUrl,
                        fit: BoxFit.cover,

                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 50,
                              color: Colors.white54,
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Icon(
                          Icons.movie,
                          size: 50,
                          color: Colors.white54,
                        ),
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 17,
                      ),

                      const SizedBox(width: 4),

                      Text(
                        movie.voteAverage.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),

                      const Spacer(),

                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 13,
                        color: Colors.white54,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
