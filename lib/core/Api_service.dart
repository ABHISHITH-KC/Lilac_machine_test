import 'package:http/http.dart' as http;
import 'package:movie_explore_app/models/moviedetilas_model.dart';
import '../models/movie_model.dart';
import '../models/search_result_model.dart';

class ApiService {
  static const String baseUrl = "http://www.omdbapi.com/";
  static const String apiKey = "be864960";

  Future<MovieModelDart?> fetchMovie({String? imdbId, String? title}) async {
    String url = "$baseUrl?apikey=$apiKey";

    if (imdbId != null && imdbId.isNotEmpty) {
      url += "&i=$imdbId";
    } else if (title != null && title.isNotEmpty) {
      url += "&t=$title";
    } else {
      url += "&i=tt3896198"; 
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return movieModelDartFromJson(response.body);
      }
    } catch (e) {
      print("Error fetching movie: $e");
    }
    return null;
  }
  Future<MovieModelDart?> fetchMovieDetails({String? imdbId, String? title}) async {
    String url = "$baseUrl?apikey=$apiKey";
    
    if (imdbId != null && imdbId.isNotEmpty) {
      url += "&i=$imdbId";
    } else if (title != null && title.isNotEmpty) {
      url += "&t=$title";
    } else {
      url += "&i=tt3896198"; 
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return movieModelDartFromJson(response.body);
      }
    } catch (e) {
      print("Error fetching movie: $e");
    }
    return null;
  }

  Future<SearchResponse?> searchMovies(String query, {int page = 1}) async {
    String url = "$baseUrl?apikey=$apiKey&s=$query&page=$page";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return SearchResponse.fromJson(response.body);
      }
    } catch (e) {
      print("Error searching movies: $e");
    }
    return null;
  }
}
