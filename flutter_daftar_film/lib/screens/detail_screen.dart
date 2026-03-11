import 'package:flutter/material.dart';
import 'package:flutter_daftar_film/models/movie.dart';

class DetailScreen extends StatefulWidget {
  final Movie movie;

  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.movie.title)),
      body: SingleChildScrollView(
        // Tambahkan untuk scroll jika konten panjang
        padding: const EdgeInsets.all(16.0), // Tambahkan padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              widget
                      .movie
                      .backdropPath
                      .isNotEmpty // Gunakan isNotEmpty
                  ? 'https://image.tmdb.org/t/p/w500${widget.movie.backdropPath}'
                  : 'https://via.placeholder.com/500?text=No+Image',
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                // Tambahkan error handling
                height: 300,
                color: Colors.grey,
                child: const Center(child: Text('Image failed to load')),
              ),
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
