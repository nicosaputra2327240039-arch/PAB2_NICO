import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_daftar_film/models/movie.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailScreen extends StatefulWidget {
  final Movie movie;

  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkIsFavorite();
  }

  Future<void> _checkIsFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _isFavorite = prefs.containsKey('movie_${widget.movie.id}');
    });
  }

  Future<void> _toggleFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (!_isFavorite) {
      final String movieJson = jsonEncode(widget.movie.toJson());
      await prefs.setString('movie_${widget.movie.id}', movieJson);

      List<String> favoriteMovieIds =
          prefs.getStringList('favoriteMovies') ?? [];

      if (!favoriteMovieIds.contains(widget.movie.id.toString())) {
        favoriteMovieIds.add(widget.movie.id.toString());
      }

      await prefs.setStringList('favoriteMovies', favoriteMovieIds);
    } else {
      await prefs.remove('movie_${widget.movie.id}');

      List<String> favoriteMovieIds =
          prefs.getStringList('favoriteMovies') ?? [];
      favoriteMovieIds.remove(widget.movie.id.toString());

      await prefs.setStringList('favoriteMovies', favoriteMovieIds);
    }

    setState(() {
      _isFavorite = !_isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';

    return Scaffold(
      appBar: AppBar(title: Text(widget.movie.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔥 STACK DIMULAI DI SINI
            Stack(
              children: [
                Image.network(
                  (widget.movie.backdropPath != null &&
                          widget.movie.backdropPath.isNotEmpty)
                      ? '$imageBaseUrl${widget.movie.backdropPath}'
                      : 'https://via.placeholder.com/500?text=No+Image',
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 300,
                    color: Colors.grey,
                    child: const Center(child: Text('Image failed to load')),
                  ),
                ),

                /// ⭐ ICON FAVORIT (KANAN BAWAH)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: _toggleFavorite,
                    icon: _isFavorite
                        ? const Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 30,
                          )
                        : const Icon(Icons.favorite_border, size: 30),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              'Overview:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(widget.movie.overview),

            const SizedBox(height: 20),

            Row(
              children: [
                const Icon(Icons.calendar_month, color: Colors.blue),
                const SizedBox(width: 10),
                const Text(
                  'Release Date:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),
                Text(widget.movie.releaseDate),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber),
                const SizedBox(width: 10),
                const Text(
                  'Rating:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),
                Text(widget.movie.voteAverage.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
