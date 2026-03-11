import 'package:flutter/material.dart';
import 'package:flutter_daftar_film/models/movie.dart';
import 'package:flutter_daftar_film/screens/detail_screen.dart';
import 'package:flutter_daftar_film/service/api.service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();

  List<Movie> _allMovies = [];
  List<Movie> _trendingMovies = [];
  List<Movie> _popularMovies = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    try {
      final List<Map<String, dynamic>> allMoviesData = await _apiService
          .getAllMovies();
      final List<Map<String, dynamic>> trendingMoviesData = await _apiService
          .getTrendingMovies();
      final List<Map<String, dynamic>> popularMoviesData = await _apiService
          .getPopularMovies();

      setState(() {
        _allMovies = allMoviesData.map((e) => Movie.fromJson(e)).toList();
        _trendingMovies = trendingMoviesData
            .map((e) => Movie.fromJson(e))
            .toList();
        _popularMovies = popularMoviesData
            .map((e) => Movie.fromJson(e))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load movies: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(body: Center(child: Text(_errorMessage!)));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Film')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMoviesList('All Movies', _allMovies),
            _buildMoviesList('Trending Movies', _trendingMovies),
            _buildMoviesList('Popular Movies', _popularMovies),
          ],
        ),
      ),
    );
  }

  Widget _buildMoviesList(String title, List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 200,
          child: movies.isEmpty
              ? const Center(child: Text('No movies available'))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: movies.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Movie movie = movies[index];
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(movie: movie),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Image.network(
                              movie.posterPath != null &&
                                      movie.posterPath!.isNotEmpty
                                  ? 'https://image.tmdb.org/t/p/w500${movie.posterPath}'
                                  : 'https://via.placeholder.com/100?text=No+Image',
                              height: 150,
                              width: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    height: 150,
                                    width: 100,
                                    color: Colors.grey,
                                    child: const Icon(Icons.error),
                                  ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              movie.title.length > 14
                                  ? '${movie.title.substring(0, 14)}...'
                                  : movie.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
