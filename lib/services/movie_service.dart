
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/movie.dart';

class MovieService {
  static String get accessToken =>
      dotenv.get('TMDB_ACCESS_TOKEN', fallback: '');

  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    if (accessToken.isEmpty) {
      throw Exception(
        'TMDB_ACCESS_TOKEN est introuvable. Vérifie ton fichier .env.',
      );
    }

    final url = Uri.https(
      'api.themoviedb.org',
      '/3/movie/popular',
      {
        'language': 'fr-FR',
        'page': page.toString(),
      },
    );

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      final List<dynamic> results = data['results'];

      return results.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception('Erreur TMDB : ${response.statusCode}');
    }
  }
}
